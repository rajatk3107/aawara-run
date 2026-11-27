import 'dart:async';

import 'package:aawara_run/application/records_service.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/voice/voice_announcer.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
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
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    prs = PrRepository(db);
  });
  tearDown(() => db.close());

  Future<String> record(double meters, double pace) async {
    final c = RunController(activities: activities, prs: prs, voice: _Silent());
    final src = _Src();
    await c.start(src);
    await src.feed(sim.straight(meters: meters, paceSecondsPerKm: pace));
    return (await c.finish())!;
  }

  /// Index of the first stored point at or beyond [meters].
  Future<int> indexAt(String id, double meters) async {
    final pts = await activities.trackPointsFor(id);
    return pts.indexWhere((p) => p.cumulativeMeters >= meters);
  }

  test('crop trims distance, time and splits', () async {
    final id = await record(3000, 300);
    final from = await indexAt(id, 1000);
    final to = await indexAt(id, 2000);
    await activities.cropActivity(id, startIndex: from, endIndex: to);

    final row = (await activities.activityById(id))!;
    expect(row.distanceMeters, closeTo(1000, 30));
    expect(Duration(milliseconds: row.movingMs).inSeconds, closeTo(300, 10));
    final pts = await activities.trackPointsFor(id);
    expect(pts.first.cumulativeMeters, 0);
    expect(row.pointCount, pts.length);
    final km = await activities.splitsFor(id, unit: 'km');
    expect(km.first.distanceMeters, closeTo(1000, 30));
  });

  test('cropping away a PR lets the next best take over after a rebuild',
      () async {
    final fast = await record(5000, 300);
    await record(5000, 330);
    final before = (await prs.all()).firstWhere((p) => p.label == '1K');
    expect(before.activityId, fast);

    await activities.cropActivity(fast,
        startIndex: 0, endIndex: await indexAt(fast, 300));
    await RecordsService(activities: activities, prs: prs).rebuildAll();

    final after = (await prs.all()).firstWhere((p) => p.label == '1K');
    expect(after.activityId, isNot(fast));
    expect(after.bestSeconds, closeTo(330, 3));
  });

  test('crops under 50 m, with one point, or with bad indices are rejected',
      () async {
    final id = await record(1000, 300);
    final original = (await activities.activityById(id))!.distanceMeters;
    expect(() => activities.cropActivity(id, startIndex: 3, endIndex: 3),
        throwsArgumentError);
    expect(() => activities.cropActivity(id, startIndex: 0, endIndex: 5),
        throwsArgumentError);
    expect(() => activities.cropActivity(id, startIndex: 10, endIndex: 5),
        throwsArgumentError);
    expect(() => activities.cropActivity(id, startIndex: 0, endIndex: 99999),
        throwsArgumentError);
    expect((await activities.activityById(id))!.distanceMeters, original);
  });
}
