import 'package:aawara_run/domain/engines/workout_session.dart';
import 'package:aawara_run/domain/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

ResolvedStep step(
  StepKind kind, {
  double? meters,
  Duration? time,
  (double, double)? target,
  int? rep,
}) => ResolvedStep(
  WorkoutStep(kind, meters: meters, time: time),
  rep: rep,
  reps: 2,
  target: target,
);

void main() {
  final steps = [
    step(StepKind.warmup, time: const Duration(minutes: 2)),
    step(StepKind.work, meters: 400, target: (230, 240), rep: 1),
    step(StepKind.recover, time: const Duration(seconds: 60), rep: 1),
    step(StepKind.work, meters: 400, target: (230, 240), rep: 2),
  ];

  test('start announces the first step', () {
    final s = WorkoutSession(steps);
    final e = s.start(meters: 0, moving: Duration.zero);
    expect(e.single, isA<StepStarted>());
    expect((e.single as StepStarted).index, 0);
    expect(s.current, steps.first);
  });

  test('time and distance steps end on time and distance', () {
    final s = WorkoutSession(steps)..start(meters: 0, moving: Duration.zero);
    expect(
      s.update(meters: 300, moving: const Duration(seconds: 119)),
      isEmpty,
    );
    expect(s.remainingTime, const Duration(seconds: 1));
    final e = s.update(meters: 310, moving: const Duration(seconds: 120));
    expect((e.single as StepStarted).index, 1);
    expect(
      s.update(meters: 700, moving: const Duration(seconds: 200)),
      isEmpty,
    );
    expect(s.remainingMeters, closeTo(10, 1e-9));
    final next = s.update(meters: 711, moving: const Duration(seconds: 202));
    expect((next.single as StepStarted).index, 2);
  });

  test('a pause does not move a time step on', () {
    final s = WorkoutSession(steps)..start(meters: 0, moving: Duration.zero);
    // Moving time stays at 60 s while paused, whatever the clock does.
    s.update(meters: 200, moving: const Duration(seconds: 60));
    expect(s.update(meters: 200, moving: const Duration(seconds: 60)), isEmpty);
    expect(s.current, steps.first);
  });

  test('pace feedback: work steps only, after 20 s, at most every 45 s', () {
    final s = WorkoutSession(steps)..start(meters: 0, moving: Duration.zero);
    // Warm-up with no target: never.
    expect(
      s.update(
        meters: 100,
        moving: const Duration(seconds: 30),
        recentPace: 150,
      ),
      isEmpty,
    );
    s.update(meters: 300, moving: const Duration(seconds: 120));
    // 10 s into the rep: too soon.
    expect(
      s.update(
        meters: 340,
        moving: const Duration(seconds: 130),
        recentPace: 200,
      ),
      isEmpty,
    );
    final fast = s.update(
      meters: 380,
      moving: const Duration(seconds: 141),
      recentPace: 200,
    );
    expect((fast.single as PaceFeedback).tooFast, isTrue);
    // Within 45 s: quiet even though still fast.
    expect(
      s.update(
        meters: 420,
        moving: const Duration(seconds: 160),
        recentPace: 200,
      ),
      isEmpty,
    );
    // Inside the target band (+5 s grace): quiet.
    expect(
      s.update(
        meters: 500,
        moving: const Duration(seconds: 190),
        recentPace: 244,
      ),
      isEmpty,
    );
  });

  test('slow is reported too', () {
    final s = WorkoutSession([steps[1]])
      ..start(meters: 0, moving: Duration.zero);
    final e = s.update(
      meters: 100,
      moving: const Duration(seconds: 30),
      recentPace: 260,
    );
    expect((e.single as PaceFeedback).tooFast, isFalse);
  });

  test('skip moves on, and the last step ends the workout', () {
    final s = WorkoutSession(steps)..start(meters: 0, moving: Duration.zero);
    expect(
      (s.skip(meters: 10, moving: const Duration(seconds: 5)).single
              as StepStarted)
          .index,
      1,
    );
    s.skip(meters: 20, moving: const Duration(seconds: 6));
    s.skip(meters: 30, moving: const Duration(seconds: 7));
    final end = s.update(meters: 430, moving: const Duration(seconds: 100));
    expect(end.single, isA<WorkoutDone>());
    expect(s.done, isTrue);
    expect(s.current, isNull);
    expect(
      s.update(meters: 900, moving: const Duration(seconds: 300)),
      isEmpty,
    );
  });
}
