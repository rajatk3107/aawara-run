import 'sport.dart';

enum GoalPeriod { week, month, year }

enum GoalMetric { distance, time, runs }

/// A personal target such as "40 km per week" or "12 runs per month".
/// [sport] null means every sport counts.
class Goal {
  const Goal({
    required this.period,
    required this.metric,
    required this.target,
    this.sport,
  });

  final GoalPeriod period;
  final GoalMetric metric;

  /// Metres for distance, seconds for time, a count for runs.
  final double target;
  final SportType? sport;

  Map<String, Object?> toJson() => {
        'period': period.name,
        'metric': metric.name,
        'target': target,
        'sport': sport?.id,
      };

  static Goal fromJson(Map<String, Object?> j) => Goal(
        period: GoalPeriod.values.byName(j['period']! as String),
        metric: GoalMetric.values.byName(j['metric']! as String),
        target: (j['target']! as num).toDouble(),
        sport: j['sport'] == null ? null : SportType.fromId(j['sport'] as String),
      );

  @override
  bool operator ==(Object other) =>
      other is Goal &&
      other.period == period &&
      other.metric == metric &&
      other.target == target &&
      other.sport == sport;

  @override
  int get hashCode => Object.hash(period, metric, target, sport);
}

class GoalProgress {
  const GoalProgress({
    required this.done,
    required this.target,
    required this.periodStart,
    required this.periodEnd,
  });

  final double done;
  final double target;

  /// Start inclusive, end exclusive.
  final DateTime periodStart;
  final DateTime periodEnd;

  double get fraction => target <= 0 ? 0 : (done / target).clamp(0.0, 1.0);
}
