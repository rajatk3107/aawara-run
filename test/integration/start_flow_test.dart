import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// A source that never emits — models a GPS that has not acquired a fix yet.
class _SilentSource implements LocationSource {
  final _controller = StreamController<GpsPoint>.broadcast();
  bool started = false;

  @override
  Stream<GpsPoint> get stream => _controller.stream;

  @override
  Future<void> start() async => started = true;

  @override
  Future<void> stop() async {}
}

/// A source whose start() blocks, like a permission dialog awaiting input.
class _BlockingSource implements LocationSource {
  final _controller = StreamController<GpsPoint>.broadcast();
  final _gate = Completer<void>();

  @override
  Stream<GpsPoint> get stream => _controller.stream;

  @override
  Future<void> start() => _gate.future;

  void release() => _gate.complete();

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

  group('Run starts immediately', () {
    test('isRecording is true as soon as start() is called', () async {
      final controller = RunController(activities: activities, prs: prs);
      final source = _SilentSource();

      // Do not await: the UI must flip to recording without waiting.
      final future = controller.start(source);
      expect(controller.isRecording, isTrue);
      expect(controller.stats.isRecording, isTrue);

      await future;
      controller.dispose();
    });

    test('elapsed ticks even when no GPS fix has arrived', () async {
      final controller = RunController(activities: activities, prs: prs);
      final source = _SilentSource();

      await controller.start(source);
      expect(controller.stats.distanceMeters, 0);

      // Wait for the 1 s ticker to fire at least twice.
      await Future<void>.delayed(const Duration(milliseconds: 2200));

      expect(
        controller.stats.elapsed.inSeconds,
        greaterThanOrEqualTo(2),
        reason: 'timer must run without GPS points',
      );
      controller.dispose();
    });

    test('elapsed ticks while the source is still starting', () async {
      final controller = RunController(activities: activities, prs: prs);
      final source = _BlockingSource();

      // start() blocks on the gate, exactly like a permission prompt.
      final future = controller.start(source);

      await Future<void>.delayed(const Duration(milliseconds: 2200));
      expect(controller.isRecording, isTrue);
      expect(controller.stats.elapsed.inSeconds, greaterThanOrEqualTo(2));

      // Let start() finish before disposing, or the ticker fires on a
      // disposed notifier.
      source.release();
      await future;
      controller.dispose();
    });

    test('elapsed freezes while paused and resumes after', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_SilentSource());

      await Future<void>.delayed(const Duration(milliseconds: 1200));
      controller.pause();
      final atPause = controller.stats.elapsed;

      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(controller.stats.elapsed, atPause,
          reason: 'paused clock must not advance');

      controller.resume();
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(controller.stats.elapsed, greaterThan(atPause));
      controller.dispose();
    });

    test('a second start() while recording is ignored', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_SilentSource());
      final firstId = controller.activityId;

      await controller.start(_SilentSource());
      expect(controller.activityId, firstId);
      controller.dispose();
    });

    test('a source that never emits records no distance', () async {
      // Guards the regression where a simulated feed was substituted for a
      // real GPS, so a broken fix still produced a plausible-looking run.
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_SilentSource());
      await Future<void>.delayed(const Duration(milliseconds: 400));

      expect(controller.stats.distanceMeters, 0);
      expect(controller.track.pointCount, 0);
      controller.dispose();
    });
  });
}
