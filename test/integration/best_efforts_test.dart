import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/domain/models/activity.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _ScriptedSource implements LocationSource {
  _ScriptedSource(this.points);
  final List<GpsPoint> points;
  final _controller = StreamController<GpsPoint>.broadcast();

  @override
  Stream<GpsPoint> get stream => _controller.stream;

  @override
  Future<void> start() async {
    for (final p in points) {
      _controller.add(p);
    }
  }

  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  late PrRepository prs;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    prs = PrRepository(db);
  });

  tearDown(() async => db.close());

  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  group('Best efforts', () {
    test('a first run ranks every effort as an all-time best', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(
        _ScriptedSource(sim.straight(meters: 2000, paceSecondsPerKm: 300)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final id = await controller.finish();
      controller.dispose();

      final efforts = await activities.bestEffortsFor(id!);
      expect(efforts, isNotEmpty);
      expect(efforts.every((e) => e.rank == 1), isTrue);
      expect(efforts.every((e) => e.isPersonalRecord), isTrue);
      expect(efforts.first.caption, 'New best of all-time!');
    });

    test('a slower second run ranks as 2nd best, not a PR', () async {
      // First: fast.
      final c1 = RunController(activities: activities, prs: prs);
      await c1.start(
        _ScriptedSource(sim.straight(meters: 2000, paceSecondsPerKm: 270)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await c1.finish();
      c1.dispose();

      // Second: slower.
      final c2 = RunController(activities: activities, prs: prs);
      await c2.start(
        _ScriptedSource(sim.straight(meters: 2000, paceSecondsPerKm: 330)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final id = await c2.finish();
      c2.dispose();

      final efforts = await activities.bestEffortsFor(id!);
      final oneK = efforts.firstWhere((e) => e.label == '1K');
      expect(oneK.rank, 2);
      expect(oneK.isPersonalRecord, isFalse);
      expect(oneK.caption, 'New 2nd best of all-time!');
    });

    test('efforts outside the top three are unranked', () async {
      // Three progressively slower runs, then a fourth slower still.
      for (final pace in [270.0, 300.0, 330.0]) {
        final c = RunController(activities: activities, prs: prs);
        await c.start(
          _ScriptedSource(sim.straight(meters: 2000, paceSecondsPerKm: pace)),
        );
        await Future<void>.delayed(const Duration(milliseconds: 150));
        await c.finish();
        c.dispose();
      }

      final c4 = RunController(activities: activities, prs: prs);
      await c4.start(
        _ScriptedSource(sim.straight(meters: 2000, paceSecondsPerKm: 360)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final id = await c4.finish();
      c4.dispose();

      final efforts = await activities.bestEffortsFor(id!);
      final oneK = efforts.firstWhere((e) => e.label == '1K');
      expect(oneK.rank, isNull);
      expect(oneK.caption, isEmpty);
    });

    test('a faster second run ranks as a new best with improvement', () async {
      final c1 = RunController(activities: activities, prs: prs);
      await c1.start(
        _ScriptedSource(sim.straight(meters: 2000, paceSecondsPerKm: 330)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await c1.finish();
      c1.dispose();

      final c2 = RunController(activities: activities, prs: prs);
      await c2.start(
        _ScriptedSource(sim.straight(meters: 2000, paceSecondsPerKm: 270)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final id = await c2.finish();
      c2.dispose();

      final efforts = await activities.bestEffortsFor(id!);
      final oneK = efforts.firstWhere((e) => e.label == '1K');
      expect(oneK.rank, 1);
      expect(oneK.improvementSeconds, isNotNull);
      expect(oneK.improvementSeconds!, greaterThan(0));
    });

    test('efforts are ordered by rank then distance', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(
        _ScriptedSource(sim.straight(meters: 3000, paceSecondsPerKm: 300)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final id = await controller.finish();
      controller.dispose();

      final efforts = await activities.bestEffortsFor(id!);
      // All rank 1 on a first run, so distance order applies.
      final distances = efforts.map((e) => e.distanceMeters).toList();
      final sorted = [...distances]..sort();
      expect(distances, sorted);
    });
  });

  group('Rich activity stats', () {
    test('max and min elevation are recorded', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(
        _ScriptedSource(sim.straight(meters: 1000, paceSecondsPerKm: 300)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final id = await controller.finish();
      controller.dispose();

      final row = await activities.activityById(id!);
      expect(row!.maxElevation, greaterThan(0));
      expect(row.minElevation, greaterThan(0));
      expect(row.maxElevation, greaterThanOrEqualTo(row.minElevation));
    });

    test('fastest split is recorded', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(
        _ScriptedSource(sim.straight(meters: 3000, paceSecondsPerKm: 300)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final id = await controller.finish();
      controller.dispose();

      final row = await activities.activityById(id!);
      expect(row!.fastestSplitSecondsPerKm, closeTo(300, 20));
    });

    test('avg elapsed pace is slower than moving pace', () async {
      const summary = ActivitySummary(
        distanceMeters: 5000,
        elapsed: Duration(seconds: 1800),
        moving: Duration(seconds: 1500),
        elevationGain: 50,
        avgPaceSecondsPerKm: 300,
        bestPaceSecondsPerKm: 280,
        avgSpeedKmh: 12,
        calories: 400,
        loopCount: 0,
        milestoneCount: 5,
        newPrCount: 1,
        pointCount: 500,
        avgAccuracy: 5,
      );
      expect(summary.avgElapsedPaceSecondsPerKm, closeTo(360, 1));
      expect(
        summary.avgElapsedPaceSecondsPerKm,
        greaterThan(summary.avgPaceSecondsPerKm),
      );
    });
  });
}
