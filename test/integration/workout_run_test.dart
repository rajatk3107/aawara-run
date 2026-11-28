import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/voice/voice_announcer.dart';
import 'package:aawara_run/domain/engines/daniels.dart';
import 'package:aawara_run/domain/models/activity.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/domain/models/workout.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _Source implements LocationSource {
  final _c = StreamController<GpsPoint>.broadcast();
  @override
  Stream<GpsPoint> get stream => _c.stream;
  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
  Future<void> feed(List<GpsPoint> points) async {
    for (final p in points) {
      _c.add(p);
    }
    await Future<void>.delayed(const Duration(milliseconds: 60));
  }
}

class _Voice extends VoiceAnnouncer {
  final spoken = <String>[];
  bool _on = false;
  @override
  bool get enabled => _on;
  @override
  Future<void> configure({required bool enabled}) async => _on = enabled;
  @override
  Future<void> speak(String text) async {
    if (_on) spoken.add(text);
  }

  @override
  Future<void> announceMilestone(
    Milestone milestone, {
    bool useMiles = false,
  }) async {}
  @override
  Future<void> announceLoop(Loop loop) async {}
  @override
  Future<void> stop() async {}
}

const _short = Workout(
  id: 'short',
  name: 'Short reps',
  warmup: [
    WorkoutStep(
      StepKind.warmup,
      time: Duration(seconds: 60),
      pace: PaceKind.easy,
    ),
  ],
  reps: 2,
  repeat: [
    WorkoutStep(StepKind.work, meters: 200, pace: PaceKind.interval),
    WorkoutStep(StepKind.recover, time: Duration(seconds: 30)),
  ],
);

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  late _Voice voice;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
  final paces = Daniels.paces(45);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    voice = _Voice();
  });
  tearDown(() => db.close());

  RunController controller() => RunController(
    activities: activities,
    prs: PrRepository(db),
    settings: const RunSettings(
      voiceAnnouncements: true,
      announceStatus: false,
      audioCueIntervalMeters: 0,
      milestoneNotifications: false,
    ),
    voice: voice,
  );

  test('a workout laps at each step and speaks each cue', () async {
    final c = controller();
    final src = _Source();
    await c.start(src);
    // Run the whole thing at interval pace, so no pace advice is given.
    final pts = sim.straight(
      meters: 1000,
      paceSecondsPerKm: paces.interval.roundToDouble(),
    );
    await src.feed(pts.take(1).toList());
    c.startWorkout(_short, paces);
    expect(c.stats.workout!.label, 'Warm-up');
    await src.feed(pts.skip(1).toList());

    expect(c.stats.workout!.done, isTrue);
    expect(voice.spoken, [
      'Warm up, 1 minute, easy.',
      'Rep 1 of 2. 200 metres at interval pace.',
      'Recover, 30 seconds.',
      'Rep 2 of 2. 200 metres at interval pace.',
      'Recover, 30 seconds.',
      'Workout complete.',
    ]);

    final id = (await c.finish(
      details: const ActivityDetails(name: 'Reps', sport: SportType.run),
    ))!;
    final laps = await activities.lapsFor(id);
    expect(laps.map((l) => l.label), [
      'Warm-up',
      'Rep 1 of 2 · 200 m',
      'Recover',
      'Rep 2 of 2 · 200 m',
      'Recover',
    ]);
    final rep = laps[1];
    expect(rep.kind, 'work');
    expect(rep.distanceMeters, closeTo(200, 6));
    expect(rep.targetFast, closeTo(paces.interval - 5, 0.01));
    expect(rep.targetSlow, closeTo(paces.interval + 5, 0.01));
    expect(laps[2].targetFast, isNull);
  });

  test('skip ends the current step early with a lap', () async {
    final c = controller();
    final src = _Source();
    await c.start(src);
    final pts = sim.straight(meters: 300, paceSecondsPerKm: 300);
    await src.feed(pts.take(10).toList());
    c.startWorkout(_short, paces);
    await src.feed(pts.skip(10).take(10).toList());
    c.skipStep();
    expect(c.stats.workout!.label, 'Rep 1 of 2');
    expect(c.stats.lapCount, 1);
    expect(voice.spoken.last, 'Rep 1 of 2. 200 metres at interval pace.');
    await c.discard();
  });

  test('running too slowly in a rep gets a nudge', () async {
    final c = controller();
    final src = _Source();
    await c.start(src);
    final pts = sim.straight(meters: 300, paceSecondsPerKm: 420);
    await src.feed(pts.take(1).toList());
    c.startWorkout(
      const Workout(
        id: 'one',
        name: 'One rep',
        repeat: [
          WorkoutStep(StepKind.work, meters: 1000, pace: PaceKind.interval),
        ],
      ),
      paces,
    );
    await src.feed(pts.skip(1).toList());
    expect(voice.spoken, contains('Pick it up a little'));
    expect(c.stats.workout!.remainingMeters, greaterThan(600));
    await c.discard();
  });
}
