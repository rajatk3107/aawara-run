import 'package:aawara_run/domain/engines/daniels.dart';
import 'package:aawara_run/domain/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final intervals = Workout.templates.firstWhere(
    (w) => w.id == 'intervals-6x400',
  );

  test('steps flatten warm-up, repeats and cool-down in order', () {
    final kinds = intervals.steps.map((s) => s.kind).toList();
    expect(kinds.first, StepKind.warmup);
    expect(kinds.last, StepKind.cooldown);
    expect(kinds.where((k) => k == StepKind.work), hasLength(6));
    expect(kinds.where((k) => k == StepKind.recover), hasLength(6));
    expect(intervals.summary, '10 min warm-up · 6 × 400 m · 10 min cool-down');
  });

  test('resolving numbers the reps and sets pace targets', () {
    final paces = Daniels.paces(45);
    final steps = intervals.resolve(paces);
    final third = steps.where((s) => s.step.kind == StepKind.work).elementAt(2);
    expect(third.rep, 3);
    expect(third.reps, 6);
    expect(third.target!.$1, closeTo(paces.interval - 5, 0.01));
    expect(third.target!.$2, closeTo(paces.interval + 5, 0.01));
    final warm = steps.first;
    expect(warm.target, (paces.easy.$1, paces.easy.$2));
    expect(steps[2].step.kind, StepKind.recover);
    expect(steps[2].target, isNull);
  });

  test('without fitness there are no targets', () {
    expect(intervals.resolve(null).every((s) => s.target == null), isTrue);
  });

  test('a workout survives JSON', () {
    final w = Workout(
      id: 'mine',
      name: 'Hills',
      warmup: const [WorkoutStep(StepKind.warmup, time: Duration(minutes: 8))],
      reps: 4,
      repeat: const [
        WorkoutStep(
          StepKind.work,
          time: Duration(seconds: 60),
          pace: PaceKind.repetition,
        ),
        WorkoutStep(StepKind.recover, meters: 200),
      ],
    );
    final back = Workout.fromJson(w.toJson());
    expect(back.name, 'Hills');
    expect(back.reps, 4);
    expect(
      back.steps.map((s) => (s.kind, s.meters, s.time, s.pace)),
      w.steps.map((s) => (s.kind, s.meters, s.time, s.pace)),
    );
  });

  test('the templates are the planned five', () {
    expect(Workout.templates.map((w) => w.id), [
      'intervals-6x400',
      'cruise-3x1mi',
      'tempo-20',
      'easy-30',
      'long-12k',
    ]);
  });
}
