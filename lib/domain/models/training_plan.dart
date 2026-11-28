import '../engines/progress_engine.dart';

enum PlanGoal {
  fiveK('5K', 5000),
  tenK('10K', 10000);

  const PlanGoal(this.label, this.meters);
  final String label;
  final double meters;
}

enum SessionKind { easy, long, intervals, tempo, race }

/// One planned run.
class PlanSession {
  const PlanSession(this.kind, this.meters, {this.workoutId});

  final SessionKind kind;
  final double meters;

  /// The workout template to run, for quality days.
  final String? workoutId;

  String get title => switch (kind) {
    SessionKind.easy => 'Easy run',
    SessionKind.long => 'Long run',
    SessionKind.intervals => 'Intervals',
    SessionKind.tempo => 'Tempo run',
    SessionKind.race => 'Race day',
  };

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'meters': meters,
    if (workoutId != null) 'workout': workoutId,
  };

  static PlanSession fromJson(Map<String, Object?> j) => PlanSession(
    SessionKind.values.byName(j['kind'] as String),
    (j['meters'] as num).toDouble(),
    workoutId: j['workout'] as String?,
  );
}

class PlanDay {
  const PlanDay(this.date, this.session);

  /// Midnight, local.
  final DateTime date;
  final PlanSession session;
}

class PlanWeek {
  const PlanWeek(this.monday, this.days);
  final DateTime monday;
  final List<PlanDay> days;

  double get totalMeters => days.fold(0, (s, d) => s + d.session.meters);
}

class TrainingPlan {
  const TrainingPlan({
    required this.goal,
    required this.raceDate,
    required this.runsPerWeek,
    required this.days,
  });

  final PlanGoal goal;
  final DateTime raceDate;
  final int runsPerWeek;

  /// Sessions in date order (rest days aren't listed).
  final List<PlanDay> days;

  List<PlanWeek> get weeks {
    final byMonday = <DateTime, List<PlanDay>>{};
    for (final d in days) {
      byMonday.putIfAbsent(ProgressEngine.mondayOf(d.date), () => []).add(d);
    }
    final mondays = byMonday.keys.toList()..sort();
    return [for (final m in mondays) PlanWeek(m, byMonday[m]!)];
  }

  PlanDay? on(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    for (final p in days) {
      if (p.date == d) return p;
    }
    return null;
  }

  /// Moves the session on [from] to [to]; a session already on [to] moves
  /// to [from] (the two swap).
  TrainingPlan move(DateTime from, DateTime to) {
    final a = on(from), b = on(to);
    if (a == null) return this;
    final out = [
      for (final d in days)
        if (d.date != a.date && d.date != b?.date) d,
      PlanDay(DateTime(to.year, to.month, to.day), a.session),
      if (b != null) PlanDay(a.date, b.session),
    ]..sort((x, y) => x.date.compareTo(y.date));
    return TrainingPlan(
      goal: goal,
      raceDate: raceDate,
      runsPerWeek: runsPerWeek,
      days: out,
    );
  }

  Map<String, Object?> toJson() => {
    'goal': goal.name,
    'race': raceDate.toIso8601String(),
    'runs': runsPerWeek,
    'days': [
      for (final d in days)
        {'date': d.date.toIso8601String(), ...d.session.toJson()},
    ],
  };

  static TrainingPlan fromJson(Map<String, Object?> j) => TrainingPlan(
    goal: PlanGoal.values.byName(j['goal'] as String),
    raceDate: DateTime.parse(j['race'] as String),
    runsPerWeek: (j['runs'] as num).toInt(),
    days: [
      for (final d in (j['days'] as List))
        PlanDay(
          DateTime.parse((d as Map)['date'] as String),
          PlanSession.fromJson(d.cast<String, Object?>()),
        ),
    ],
  );
}

enum DayStatus { done, missed, today, upcoming }

abstract final class PlanStatus {
  /// Done when a run-family activity that day covers at least 70% of the
  /// session's distance.
  static DayStatus of(
    PlanDay day,
    List<ActivityFacts> facts, {
    required DateTime now,
  }) {
    final next = DateTime(day.date.year, day.date.month, day.date.day + 1);
    final done = facts.any(
      (f) =>
          f.sport.countsTowardRunRecords &&
          !f.startedAt.isBefore(day.date) &&
          f.startedAt.isBefore(next) &&
          f.distanceMeters >= day.session.meters * 0.7,
    );
    if (done) return DayStatus.done;
    final today = DateTime(now.year, now.month, now.day);
    if (day.date == today) return DayStatus.today;
    return day.date.isBefore(today) ? DayStatus.missed : DayStatus.upcoming;
  }
}
