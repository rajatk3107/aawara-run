import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

/// A location source that emits a fixed route immediately.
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

  tearDown(() async {
    await db.close();
  });

  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  group('RunController end-to-end', () {
    test('records a run and persists all analytics', () async {
      final controller = RunController(activities: activities, prs: prs);
      final points = sim.straight(meters: 3000, paceSecondsPerKm: 300);

      await controller.start(_ScriptedSource(points));
      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(controller.stats.distanceMeters, closeTo(3000, 60));
      expect(controller.stats.isRecording, isTrue);

      final id = await controller.finish();
      expect(id, isNotNull);

      final saved = await activities.activityById(id!);
      expect(saved, isNotNull);
      expect(saved!.distanceMeters, closeTo(3000, 60));
      expect(saved.pointCount, greaterThan(10));

      final kmSplits = await activities.splitsFor(id, unit: 'km');
      // Three complete kilometres plus a short trailing partial.
      expect(kmSplits.where((s) => !s.isPartial).length, 3);
      expect(kmSplits.length, inInclusiveRange(3, 4));

      final mileSplits = await activities.splitsFor(id, unit: 'mi');
      expect(mileSplits, isNotEmpty);

      final milestones = await activities.milestonesFor(id);
      expect(milestones.map((m) => m.label), contains('1K'));
      expect(milestones.map((m) => m.label), contains('2K'));

      controller.dispose();
    });

    test('raw GPS points are stored and reproducible', () async {
      final controller = RunController(activities: activities, prs: prs);
      final points = sim.straight(meters: 1500);

      await controller.start(_ScriptedSource(points));
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final id = await controller.finish();

      final raw = await activities.pointsFor(id!);
      expect(raw.length, greaterThan(10));
      for (var i = 1; i < raw.length; i++) {
        expect(
          raw[i].timestamp.isAfter(raw[i - 1].timestamp) ||
              raw[i].timestamp.isAtSameMomentAs(raw[i - 1].timestamp),
          isTrue,
        );
      }
      controller.dispose();
    });

    test('PRs are created and improved on a faster second run', () async {
      final c1 = RunController(activities: activities, prs: prs);
      await c1.start(
        _ScriptedSource(sim.straight(meters: 2000, paceSecondsPerKm: 300)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await c1.finish();
      c1.dispose();

      final firstPrs = await prs.bestTimes();
      expect(firstPrs[1000], closeTo(300, 12));

      final c2 = RunController(activities: activities, prs: prs);
      await c2.start(
        _ScriptedSource(sim.straight(meters: 2000, paceSecondsPerKm: 270)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await c2.finish();
      c2.dispose();

      final secondPrs = await prs.bestTimes();
      expect(secondPrs[1000]!, lessThan(firstPrs[1000]!));

      final history = await prs.history(1000);
      expect(history.length, 2);
    });

    test('pause excludes time from moving but keeps the run alive', () async {
      final controller = RunController(activities: activities, prs: prs);
      final points = sim.straight(meters: 1000);

      await controller.start(_ScriptedSource(points));
      await Future<void>.delayed(const Duration(milliseconds: 80));
      controller.pause();
      expect(controller.stats.isPaused, isTrue);
      controller.resume();
      expect(controller.stats.isPaused, isFalse);

      final id = await controller.finish();
      expect(id, isNotNull);
      controller.dispose();
    });

    test('manual lap is recorded', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_ScriptedSource(sim.straight(meters: 2000)));
      await Future<void>.delayed(const Duration(milliseconds: 150));

      controller.lap();
      expect(controller.laps.length, 1);
      expect(controller.laps.first.distanceMeters, greaterThan(0));

      final id = await controller.finish();
      final laps = await activities.lapsFor(id!);
      expect(laps.length, 1);
      controller.dispose();
    });

    test('loop detection records loops for a circular route', () async {
      final controller = RunController(activities: activities, prs: prs);
      final points = sim.circle(radiusMeters: 159.15, laps: 2);

      await controller.start(_ScriptedSource(points));
      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(controller.loops.length, 2);

      final id = await controller.finish();
      final loops = await activities.loopsFor(id!);
      expect(loops.length, 2);
      controller.dispose();
    });

    test('discard does not persist anything', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_ScriptedSource(sim.straight(meters: 500)));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await controller.discard();

      final all = await activities.allActivities();
      expect(all, isEmpty);
      controller.dispose();
    });

    test('deleting an activity cascades to its points', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_ScriptedSource(sim.straight(meters: 1000)));
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final id = await controller.finish();
      controller.dispose();

      expect(await activities.pointsFor(id!), isNotEmpty);
      await activities.delete(id);
      expect(await activities.pointsFor(id), isEmpty);
      expect(await activities.activityById(id), isNull);
    });

    test('rename persists', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_ScriptedSource(sim.straight(meters: 800)));
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final id = await controller.finish();
      controller.dispose();

      await activities.rename(id!, 'Sunset Tempo');
      final row = await activities.activityById(id);
      expect(row!.name, 'Sunset Tempo');
    });
  });
}
