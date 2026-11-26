import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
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

  group('Per-run loop mode', () {
    test('automatic mode detects loops on a circular route', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(
        _ScriptedSource(sim.circle(radiusMeters: 159.15, laps: 2)),
        autoLoopDetection: true,
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(controller.autoLoopForRun, isTrue);
      expect(controller.loops.length, 2);
      controller.dispose();
    });

    test('manual mode never auto-detects, even on a perfect loop', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(
        _ScriptedSource(sim.circle(radiusMeters: 159.15, laps: 3)),
        autoLoopDetection: false,
      );
      await Future<void>.delayed(const Duration(milliseconds: 250));

      expect(controller.autoLoopForRun, isFalse);
      expect(controller.loops, isEmpty);
      controller.dispose();
    });

    test('manual mode still records loops via the LOOP button', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(
        _ScriptedSource(sim.circle(radiusMeters: 159.15, laps: 2)),
        autoLoopDetection: false,
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(controller.loops, isEmpty);

      controller.manualLoop();
      expect(controller.loops.length, 1);
      expect(controller.loops.first.autoDetected, isFalse);

      controller.manualLoop();
      expect(controller.loops.length, 2);

      final id = await controller.finish();
      final saved = await activities.loopsFor(id!);
      expect(saved.length, 2);
      expect(saved.every((l) => !l.autoDetected), isTrue);
      controller.dispose();
    });

    test('per-run choice overrides the persisted preference', () async {
      // Preference says auto, run says manual.
      final controller = RunController(
        activities: activities,
        prs: prs,
        settings: const RunSettings(autoLoopDetection: true),
      );
      await controller.start(
        _ScriptedSource(sim.circle(radiusMeters: 159.15, laps: 2)),
        autoLoopDetection: false,
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(controller.autoLoopForRun, isFalse);
      expect(controller.loops, isEmpty);
      controller.dispose();
    });

    test('changing global settings mid-run does not flip the mode', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(
        _ScriptedSource(sim.circle(radiusMeters: 159.15, laps: 2)),
        autoLoopDetection: false,
      );
      await Future<void>.delayed(const Duration(milliseconds: 120));

      // Simulate the settings screen toggling auto-loop on.
      controller.updateSettings(
        const RunSettings(autoLoopDetection: true),
      );

      expect(controller.autoLoopForRun, isFalse);
      controller.dispose();
    });

    test('defaults to the persisted preference when not specified', () async {
      final controller = RunController(
        activities: activities,
        prs: prs,
        settings: const RunSettings(autoLoopDetection: false),
      );
      await controller.start(_ScriptedSource(sim.straight(meters: 500)));
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(controller.autoLoopForRun, isFalse);
      controller.dispose();
    });
  });
}
