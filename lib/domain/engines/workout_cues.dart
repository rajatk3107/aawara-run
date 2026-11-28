import '../models/workout.dart';

/// "Warm-up", "Rep 3 of 6", "Recover", "Cool-down", "Run".
String stepLabel(ResolvedStep s) => switch (s.step.kind) {
  StepKind.warmup => 'Warm-up',
  StepKind.cooldown => 'Cool-down',
  StepKind.recover => 'Recover',
  StepKind.work =>
    s.reps > 1 && s.rep != null ? 'Rep ${s.rep} of ${s.reps}' : 'Run',
};

/// The lap name stored for a step: work steps add their amount.
String lapLabel(ResolvedStep s) => s.step.kind == StepKind.work
    ? '${stepLabel(s)} · ${s.step.amount}'
    : stepLabel(s);

String _spokenAmount(WorkoutStep s) {
  final m = s.meters;
  if (m != null) {
    if ((m - 1609.344).abs() < 1) return '1 mile';
    if (m < 1000) return '${m.round()} metres';
    final km = m / 1000;
    return '${km == km.roundToDouble() ? km.round() : km.toStringAsFixed(1)} kilometres';
  }
  final t = s.time ?? Duration.zero;
  String unit(int n, String one) => '$n $one${n == 1 ? '' : 's'}';
  final min = t.inMinutes, sec = t.inSeconds % 60;
  if (min == 0) return unit(sec, 'second');
  if (sec == 0) return unit(min, 'minute');
  return '${unit(min, 'minute')} ${unit(sec, 'second')}';
}

String _paceWords(PaceKind p) => switch (p) {
  PaceKind.none => '',
  PaceKind.easy => ', easy',
  PaceKind.marathon => ' at marathon pace',
  PaceKind.threshold => ' at threshold pace',
  PaceKind.interval => ' at interval pace',
  PaceKind.repetition => ' at repetition pace',
};

/// What the voice says when a step starts.
String stepPhrase(ResolvedStep s) {
  final amount = _spokenAmount(s.step);
  final pace = _paceWords(s.step.pace);
  return switch (s.step.kind) {
    StepKind.warmup => 'Warm up, $amount$pace.',
    StepKind.cooldown => 'Cool down, $amount$pace.',
    StepKind.recover => 'Recover, $amount.',
    StepKind.work =>
      s.reps > 1 && s.rep != null
          ? '${stepLabel(s)}. $amount$pace.'
          : 'Run $amount$pace.',
  };
}

const workoutDonePhrase = 'Workout complete.';
const tooFastPhrase = 'Ease off a little';
const tooSlowPhrase = 'Pick it up a little';
