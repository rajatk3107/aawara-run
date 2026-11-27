import 'dart:async';

import 'package:aawara_run/application/records_service.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/voice/voice_announcer.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/distances.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _Src implements LocationSource {
  final _c = StreamController<GpsPoint>.broadcast();
  @override
  Stream<GpsPoint> get stream => _c.stream;
  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
  Future<void> feed(List<GpsPoint> pts) async {
    for (final p in pts) {
      _c.add(p);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

class _Silent extends VoiceAnnouncer {
  @override
  Future<void> configure({required bool enabled}) async {}
  @override
  Future<void> speak(String text) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  late PrRepository prs;
  late RecordsService service;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    prs = PrRepository(db);
    service = RecordsService(activities: activities, prs: prs);
  });
  tearDown(() => db.close());

  Future<String> record(List<GpsPoint> pts,
      {SportType sport = SportType.run}) async {
    final c = RunController(activities: activities, prs: prs, voice: _Silent());
    final src = _Src();
    await c.start(src, sport: sport);
    await src.feed(pts);
    return (await c.finish())!;
  }

  test('default ladder spans 400M to MARATHON with stable labels', () {
    final labels = Distances.defaultPrDistances.map((d) => d.label).toList();
    expect(labels, [
      '400M', '½MI', '1K', '1MI', '2K', '3K', '2MI', '5K', '10K',
      '15K', '10MI', '20K', 'HALF', '30K', 'MARATHON',
    ]);
    for (final d in Distances.defaultPrDistances) {
      expect(Distances.labelFor(d.meters), d.label);
    }
  });

  test('rebuild with no activities clears records and returns 0', () async {
    expect(await service.rebuildAll(), 0);
    expect(await prs.all(), isEmpty);
  });

  test('rebuild reproduces the PRs and ranks a live recording produced',
      () async {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    final first = await record(sim.straight(
        meters: 5200, paceSecondsPerKm: 330, startAt: DateTime(2026, 11, 1, 7)));
    final second = await record(sim.straight(
        meters: 5200, paceSecondsPerKm: 300, startAt: DateTime(2026, 11, 8, 7)));

    Future<Map<String, Object>> snapshot() async => {
          'prs': [
            for (final p in await prs.all()) '${p.label}:${p.bestSeconds}',
          ]..sort(),
          'first': [
            for (final e in await activities.bestEffortsFor(first))
              '${e.label}:${e.seconds}:${e.rank}',
          ]..sort(),
          'second': [
            for (final e in await activities.bestEffortsFor(second))
              '${e.label}:${e.seconds}:${e.rank}',
          ]..sort(),
        };

    final before = await snapshot();
    expect(await service.rebuildAll(), 2);
    final after = await snapshot();
    expect(after, before);
  });

  test('rebuild ignores rides and manual activities', () async {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    await record(sim.straight(meters: 3000, paceSecondsPerKm: 150),
        sport: SportType.ride);
    await activities.saveManual(
      details: const ActivityDetails(name: 'Treadmill', sport: SportType.run),
      startedAt: DateTime(2026, 11, 2, 7),
      duration: const Duration(minutes: 30),
      distanceMeters: 5000,
    );
    expect(await service.rebuildAll(), 0);
    expect(await prs.all(), isEmpty);
  });

  test('deleting the run that holds a PR falls back to the next best',
      () async {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    final slow = await record(sim.straight(
        meters: 1200, paceSecondsPerKm: 330, startAt: DateTime(2026, 11, 1, 7)));
    final fast = await record(sim.straight(
        meters: 1200, paceSecondsPerKm: 300, startAt: DateTime(2026, 11, 8, 7)));
    Future<String> holderOf1K() async =>
        (await prs.all()).firstWhere((p) => p.label == '1K').activityId;
    expect(await holderOf1K(), fast);

    await service.deleteActivity(fast);

    expect(await activities.activityById(fast), isNull);
    expect(await holderOf1K(), slow);
  });

  test('changing a run to a ride removes its records', () async {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    final id = await record(sim.straight(meters: 1200, paceSecondsPerKm: 300));
    expect(await prs.all(), isNotEmpty);

    final details = (await activities.detailsFor(id))!;
    await service.updateDetails(id, details.copyWith(sport: SportType.ride));

    expect((await activities.detailsFor(id))!.sport, SportType.ride);
    expect(await prs.all(), isEmpty);
    expect(await activities.bestEffortsFor(id), isEmpty);
  });

  test('rebuild reports progress ending at done == total', () async {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    await record(sim.straight(meters: 1200, startAt: DateTime(2026, 11, 1, 7)));
    await record(sim.straight(meters: 1200, startAt: DateTime(2026, 11, 8, 7)));
    await activities.saveManual(
      details: const ActivityDetails(name: 'Gym', sport: SportType.workout),
      startedAt: DateTime(2026, 11, 9, 7),
      duration: const Duration(minutes: 30),
    );
    final seen = <(int, int)>[];
    await service.rebuildAll(onProgress: (d, t) => seen.add((d, t)));
    expect(seen.last, (3, 3));
    for (var i = 1; i < seen.length; i++) {
      expect(seen[i].$1, greaterThanOrEqualTo(seen[i - 1].$1));
    }
  });

  test('a record pointing at a deleted run is repaired by the check',
      () async {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    final slow = await record(sim.straight(
        meters: 1200, paceSecondsPerKm: 330, startAt: DateTime(2026, 11, 1, 7)));
    final fast = await record(sim.straight(
        meters: 1200, paceSecondsPerKm: 300, startAt: DateTime(2026, 11, 8, 7)));
    expect(await service.ensureConsistent(), isTrue,
        reason: 'first check after updating');
    expect(await service.ensureConsistent(), isFalse,
        reason: 'nothing to repair');

    // Older builds deleted the run without touching its records.
    await activities.delete(fast);
    expect(await service.ensureConsistent(), isTrue);
    final holder =
        (await prs.all()).firstWhere((p) => p.label == '1K').activityId;
    expect(holder, slow);
  });

  test('the first check after updating fills in new PR distances', () async {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    await record(sim.straight(meters: 1200, paceSecondsPerKm: 300));
    // A database from before 400 m was on the PR ladder.
    await db.customStatement(
        'DELETE FROM best_efforts WHERE distance_meters < 500');
    await db.customStatement(
        'DELETE FROM personal_records WHERE distance_meters < 500');
    expect((await prs.all()).map((p) => p.label), isNot(contains('400M')));

    expect(await service.ensureConsistent(), isTrue);
    expect((await prs.all()).map((p) => p.label), contains('400M'));
  });
}
