import '../models/goal.dart';
import '../models/sport.dart';

/// The minimum about an activity that progress analysis needs.
class ActivityFacts {
  const ActivityFacts({
    required this.startedAt,
    required this.distanceMeters,
    required this.moving,
    required this.elevationGain,
    required this.sport,
    this.id,
  });

  /// The activity this came from, when the caller needs to open it.
  final String? id;
  final DateTime startedAt;
  final double distanceMeters;
  final Duration moving;
  final double elevationGain;
  final SportType sport;
}

enum ProgressMetric { distance, time, elevation, count }

enum ProgressRange { oneMonth, threeMonths, sixMonths, yearToDate, oneYear }

class Bucket {
  const Bucket(this.weekStart, this.value);

  /// Monday 00:00 of the week.
  final DateTime weekStart;

  /// Metres, seconds, metres of climb, or a count, per the metric.
  final double value;
}

/// Weekly totals, period comparisons, streaks and goals. Weeks start on
/// Monday. Every function takes `now` so results are testable.
abstract final class ProgressEngine {
  static DateTime mondayOf(DateTime d) =>
      DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));

  static double valueOf(ActivityFacts f, ProgressMetric m) => switch (m) {
        ProgressMetric.distance => f.distanceMeters,
        ProgressMetric.time => f.moving.inSeconds.toDouble(),
        ProgressMetric.elevation => f.elevationGain,
        ProgressMetric.count => 1,
      };

  /// Start of the window a range covers, ending at [now].
  static DateTime rangeStart(ProgressRange r, DateTime now) => switch (r) {
        ProgressRange.oneMonth => now.subtract(const Duration(days: 30)),
        ProgressRange.threeMonths => now.subtract(const Duration(days: 91)),
        ProgressRange.sixMonths => now.subtract(const Duration(days: 182)),
        ProgressRange.yearToDate => DateTime(now.year),
        ProgressRange.oneYear => now.subtract(const Duration(days: 365)),
      };

  /// One bucket per Monday-week from the range start to this week.
  static List<Bucket> weekly(
    List<ActivityFacts> facts,
    ProgressMetric metric,
    ProgressRange range, {
    required DateTime now,
  }) {
    final first = mondayOf(rangeStart(range, now));
    final last = mondayOf(now);
    final totals = <DateTime, double>{};
    for (var w = first; !w.isAfter(last); w = DateTime(w.year, w.month, w.day + 7)) {
      totals[w] = 0;
    }
    for (final f in facts) {
      final w = mondayOf(f.startedAt);
      if (totals.containsKey(w) && !f.startedAt.isAfter(now)) {
        totals[w] = totals[w]! + valueOf(f, metric);
      }
    }
    return [for (final e in totals.entries) Bucket(e.key, e.value)];
  }

  /// Totals for the range window and the same-length window before it.
  static (double, double) compare(
    List<ActivityFacts> facts,
    ProgressMetric metric,
    ProgressRange range, {
    required DateTime now,
  }) {
    final start = rangeStart(range, now);
    final previousStart = start.subtract(now.difference(start));
    var current = 0.0, previous = 0.0;
    for (final f in facts) {
      final t = f.startedAt;
      if (!t.isBefore(start) && !t.isAfter(now)) {
        current += valueOf(f, metric);
      } else if (!t.isBefore(previousStart) && t.isBefore(start)) {
        previous += valueOf(f, metric);
      }
    }
    return (current, previous);
  }

  /// Consecutive Monday-weeks with at least one activity. An empty current
  /// week doesn't break the streak yet; counting starts from last week.
  static int streakWeeks(List<ActivityFacts> facts, {required DateTime now}) {
    final active = {for (final f in facts) mondayOf(f.startedAt)};
    var week = mondayOf(now);
    if (!active.contains(week)) week = DateTime(week.year, week.month, week.day - 7);
    var streak = 0;
    while (active.contains(week)) {
      streak++;
      week = DateTime(week.year, week.month, week.day - 7);
    }
    return streak;
  }

  /// Activities grouped by calendar day, for days in [from]..[to] inclusive.
  static Map<DateTime, List<ActivityFacts>> byDay(
    List<ActivityFacts> facts,
    DateTime from,
    DateTime to,
  ) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day + 1);
    final out = <DateTime, List<ActivityFacts>>{};
    for (final f in facts) {
      final t = f.startedAt;
      if (t.isBefore(start) || !t.isBefore(end)) continue;
      out.putIfAbsent(DateTime(t.year, t.month, t.day), () => []).add(f);
    }
    return out;
  }

  static GoalProgress goalProgress(
    Goal goal,
    List<ActivityFacts> facts, {
    required DateTime now,
  }) {
    final (start, end) = switch (goal.period) {
      GoalPeriod.week => (
          mondayOf(now),
          DateTime(mondayOf(now).year, mondayOf(now).month, mondayOf(now).day + 7)
        ),
      GoalPeriod.month => (
          DateTime(now.year, now.month),
          DateTime(now.year, now.month + 1)
        ),
      GoalPeriod.year => (DateTime(now.year), DateTime(now.year + 1)),
    };
    var done = 0.0;
    for (final f in facts) {
      if (f.startedAt.isBefore(start) || !f.startedAt.isBefore(end)) continue;
      if (goal.sport != null && f.sport != goal.sport) continue;
      done += switch (goal.metric) {
        GoalMetric.distance => f.distanceMeters,
        GoalMetric.time => f.moving.inSeconds.toDouble(),
        GoalMetric.runs => 1,
      };
    }
    return GoalProgress(
        done: done, target: goal.target, periodStart: start, periodEnd: end);
  }
}
