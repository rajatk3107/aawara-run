import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/voice/voice_announcer.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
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
  final home = SimRoute(startLat: 12.9716, startLon: 77.5946);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    prs = PrRepository(db);
  });
  tearDown(() => db.close());

  Future<String> record(List<GpsPoint> pts, {SportType sport = SportType.run}) async {
    final c = RunController(activities: activities, prs: prs, voice: _Silent());
    final src = _Src();
    await c.start(src, sport: sport);
    await src.feed(pts);
    return (await c.finish())!;
  }

  test('matchedActivities returns the run and its repeats, oldest first, '
      'skipping rides, manual entries and other routes', () async {
    final first = await record(home.straight(meters: 2000, paceSecondsPerKm: 330));
    final repeat = await record(home.straight(meters: 2000, paceSecondsPerKm: 300));
    await record(home.straight(meters: 2000, paceSecondsPerKm: 150),
        sport: SportType.ride);
    final (lat, lon) = Geo.offset(home.startLat, home.startLon, 0, 3000);
    await record(SimRoute(startLat: lat, startLon: lon).straight(meters: 2000));
    await activities.saveManual(
      details: const ActivityDetails(name: 'Treadmill', sport: SportType.run),
      startedAt: DateTime(2026, 11, 2, 7),
      duration: const Duration(minutes: 11),
      distanceMeters: 2000,
    );

    final matched = await activities.matchedActivities(repeat);
    // Recorded back to back, both runs start in the same second, so check
    // membership and that the list is ordered by start time.
    expect(matched.map((m) => m.activityId).toSet(), {first, repeat});
    for (var i = 1; i < matched.length; i++) {
      expect(matched[i].startedAt.isBefore(matched[i - 1].startedAt), isFalse);
    }
  });

  test('a run with no repeats returns only itself; manual returns nothing',
      () async {
    final solo = await record(home.straight(meters: 1500));
    expect((await activities.matchedActivities(solo)).length, 1);
    final manual = await activities.saveManual(
      details: const ActivityDetails(name: 'Gym', sport: SportType.workout),
      startedAt: DateTime(2026, 11, 2, 7),
      duration: const Duration(minutes: 30),
    );
    expect(await activities.matchedActivities(manual), isEmpty);
  });

  test('endpointsFor gives the first and last stored fix', () async {
    final id = await record(home.straight(meters: 1500));
    final all = await activities.pointsFor(id);
    final (first, last) = (await activities.endpointsFor(id))!;
    expect((first.lat, first.lon), (all.first.lat, all.first.lon));
    expect((last.lat, last.lon), (all.last.lat, all.last.lon));
    expect(await activities.endpointsFor('missing'), isNull);
  });
}
