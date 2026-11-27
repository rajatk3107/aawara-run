import 'progress_engine.dart';

/// One calendar month of training, optionally with the month before it.
class RecapStats {
  const RecapStats({
    required this.month,
    required this.distanceMeters,
    required this.moving,
    required this.elevationGain,
    required this.count,
    required this.activeDays,
    required this.longestMeters,
    required this.perDayMeters,
    this.previous,
  });

  /// The 1st of the month, 00:00.
  final DateTime month;
  final double distanceMeters;
  final Duration moving;
  final double elevationGain;
  final int count;
  final int activeDays;
  final double longestMeters;

  /// Metres per day; index 0 is the 1st.
  final List<double> perDayMeters;

  /// The month before, without its own [previous].
  final RecapStats? previous;
}

abstract final class MonthlyRecap {
  static RecapStats compute(List<ActivityFacts> facts, DateTime month) =>
      _month(facts, DateTime(month.year, month.month), withPrevious: true);

  static RecapStats _month(List<ActivityFacts> facts, DateTime start,
      {required bool withPrevious}) {
    final end = DateTime(start.year, start.month + 1);
    final days = DateTime(start.year, start.month + 1, 0).day;
    final perDay = List<double>.filled(days, 0);
    final active = <int>{};
    var distance = 0.0, elevation = 0.0, longest = 0.0;
    var moving = Duration.zero;
    var count = 0;
    for (final f in facts) {
      if (f.startedAt.isBefore(start) || !f.startedAt.isBefore(end)) continue;
      count++;
      distance += f.distanceMeters;
      elevation += f.elevationGain;
      moving += f.moving;
      if (f.distanceMeters > longest) longest = f.distanceMeters;
      perDay[f.startedAt.day - 1] += f.distanceMeters;
      active.add(f.startedAt.day);
    }
    return RecapStats(
      month: start,
      distanceMeters: distance,
      moving: moving,
      elevationGain: elevation,
      count: count,
      activeDays: active.length,
      longestMeters: longest,
      perDayMeters: perDay,
      previous: withPrevious
          ? _month(facts, DateTime(start.year, start.month - 1),
              withPrevious: false)
          : null,
    );
  }
}
