import '../models/workout.dart';

sealed class WorkoutEvent {
  const WorkoutEvent();
}

class StepStarted extends WorkoutEvent {
  const StepStarted(this.step, this.index);
  final ResolvedStep step;
  final int index;
}

class PaceFeedback extends WorkoutEvent {
  const PaceFeedback({required this.tooFast});
  final bool tooFast;
}

class WorkoutDone extends WorkoutEvent {
  const WorkoutDone();
}

/// Walks through a workout's steps as distance and moving time grow. Time
/// steps run on moving time, so pauses don't count.
class WorkoutSession {
  WorkoutSession(this.steps);

  final List<ResolvedStep> steps;

  /// Pace advice waits this long into a step, then this long between.
  static const settle = Duration(seconds: 20);
  static const quiet = Duration(seconds: 45);

  /// Seconds per km of slack outside the target before we say anything.
  static const grace = 5.0;

  int _index = -1;
  double _startMeters = 0;
  Duration _startMoving = Duration.zero;
  double _meters = 0;
  Duration _moving = Duration.zero;
  Duration? _lastAdvice;

  int get index => _index;
  bool get done => _index >= steps.length;
  ResolvedStep? get current =>
      _index >= 0 && _index < steps.length ? steps[_index] : null;

  /// Metres left in a distance step (0 for time steps).
  double get remainingMeters {
    final m = current?.step.meters;
    return m == null ? 0 : (m - (_meters - _startMeters)).clamp(0, m);
  }

  /// Time left in a time step (zero for distance steps).
  Duration get remainingTime {
    final t = current?.step.time;
    if (t == null) return Duration.zero;
    final left = t - (_moving - _startMoving);
    return left.isNegative ? Duration.zero : left;
  }

  /// Fraction of the current step done.
  double get stepProgress {
    final s = current?.step;
    if (s == null) return 1;
    if (s.meters != null) {
      return ((_meters - _startMeters) / s.meters!).clamp(0, 1);
    }
    final t = s.time?.inMilliseconds ?? 0;
    return t == 0
        ? 1
        : ((_moving - _startMoving).inMilliseconds / t).clamp(0, 1);
  }

  List<WorkoutEvent> start({required double meters, required Duration moving}) {
    _meters = meters;
    _moving = moving;
    return _advance();
  }

  List<WorkoutEvent> update({
    required double meters,
    required Duration moving,
    double? recentPace,
  }) {
    if (done || _index < 0) return const [];
    _meters = meters;
    _moving = moving;
    final events = <WorkoutEvent>[];
    while (!done && _finished(current!)) {
      events.addAll(_advance());
    }
    if (events.isNotEmpty || done) return events;

    final step = current!;
    final target = step.target;
    if (step.step.kind == StepKind.work &&
        target != null &&
        recentPace != null &&
        recentPace > 0 &&
        moving - _startMoving >= settle &&
        (_lastAdvice == null || moving - _lastAdvice! >= quiet)) {
      if (recentPace < target.$1 - grace) {
        _lastAdvice = moving;
        return const [PaceFeedback(tooFast: true)];
      }
      if (recentPace > target.$2 + grace) {
        _lastAdvice = moving;
        return const [PaceFeedback(tooFast: false)];
      }
    }
    return const [];
  }

  /// Ends the current step now.
  List<WorkoutEvent> skip({required double meters, required Duration moving}) {
    if (done) return const [];
    _meters = meters;
    _moving = moving;
    return _advance();
  }

  bool _finished(ResolvedStep s) {
    final m = s.step.meters;
    if (m != null) return _meters - _startMeters >= m;
    final t = s.step.time;
    return t != null && _moving - _startMoving >= t;
  }

  List<WorkoutEvent> _advance() {
    _index++;
    _startMeters = _meters;
    _startMoving = _moving;
    _lastAdvice = null;
    if (done) return const [WorkoutDone()];
    return [StepStarted(steps[_index], _index)];
  }
}
