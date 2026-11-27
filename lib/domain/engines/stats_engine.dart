import '../models/sport.dart';
import 'progress_engine.dart';

/// Totals over a period.
class PeriodTotals {
  const PeriodTotals({
    this.count = 0,
    this.meters = 0,
    this.moving = Duration.zero,
    this.climb = 0,
  });

  final int count;
  final double meters;
  final Duration moving;
  final double climb;

  PeriodTotals operator +(ActivityFacts f) => PeriodTotals(
    count: count + 1,
    meters: meters + f.distanceMeters,
    moving: moving + f.moving,
    climb: climb + f.elevationGain,
  );
}

class AllTimeStats {
  const AllTimeStats({
    required this.totals,
    required this.longestMeters,
    required this.biggestClimb,
    required this.bestWeekMeters,
    required this.bestWeek,
    required this.bestMonthMeters,
    required this.bestMonth,
    required this.longestDayStreak,
  });

  final PeriodTotals totals;
  final double longestMeters;
  final double biggestClimb;
  final double bestWeekMeters;

  /// Monday of the best week; null with no activities.
  final DateTime? bestWeek;
  final double bestMonthMeters;

  /// First day of the best month; null with no activities.
  final DateTime? bestMonth;
  final int longestDayStreak;
}

class StatsSummary {
  const StatsSummary({
    required this.last4Weeks,
    required this.thisYear,
    required this.allTime,
  });

  /// The 28 calendar days ending today; divide by 4 for weekly averages.
  final PeriodTotals last4Weeks;
  final PeriodTotals thisYear;
  final AllTimeStats allTime;
}

/// Recent, yearly and all-time statistics for the Statistics page.
abstract final class StatsEngine {
  static StatsSummary compute(
    List<ActivityFacts> facts, {
    required DateTime now,
    SportType? sport,
  }) {
    final mine = sport == null
        ? facts
        : [
            for (final f in facts)
              if (f.sport == sport) f,
          ];
    final windowStart = DateTime(now.year, now.month, now.day - 27);
    final yearStart = DateTime(now.year);

    var recent = const PeriodTotals();
    var year = const PeriodTotals();
    var all = const PeriodTotals();
    var longest = 0.0;
    var climb = 0.0;
    final weeks = <DateTime, double>{};
    final months = <DateTime, double>{};
    for (final f in mine) {
      final t = f.startedAt;
      all += f;
      if (!t.isBefore(windowStart)) recent += f;
      if (!t.isBefore(yearStart)) year += f;
      if (f.distanceMeters > longest) longest = f.distanceMeters;
      if (f.elevationGain > climb) climb = f.elevationGain;
      final w = ProgressEngine.mondayOf(t);
      weeks[w] = (weeks[w] ?? 0) + f.distanceMeters;
      final m = DateTime(t.year, t.month);
      months[m] = (months[m] ?? 0) + f.distanceMeters;
    }
    final bestWeek = _best(weeks);
    final bestMonth = _best(months);
    return StatsSummary(
      last4Weeks: recent,
      thisYear: year,
      allTime: AllTimeStats(
        totals: all,
        longestMeters: longest,
        biggestClimb: climb,
        bestWeekMeters: bestWeek?.value ?? 0,
        bestWeek: bestWeek?.key,
        bestMonthMeters: bestMonth?.value ?? 0,
        bestMonth: bestMonth?.key,
        longestDayStreak: longestDayStreak(mine),
      ),
    );
  }

  /// The most consecutive calendar days with at least one activity.
  static int longestDayStreak(List<ActivityFacts> facts) {
    final days = {
      for (final f in facts)
        DateTime(f.startedAt.year, f.startedAt.month, f.startedAt.day),
    }.toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final d in days) {
      final next = previous == null
          ? null
          : DateTime(previous.year, previous.month, previous.day + 1);
      run = d == next ? run + 1 : 1;
      if (run > best) best = run;
      previous = d;
    }
    return best;
  }

  static MapEntry<DateTime, double>? _best(Map<DateTime, double> m) {
    MapEntry<DateTime, double>? best;
    for (final e in m.entries) {
      if (best == null ||
          e.value > best.value ||
          (e.value == best.value && e.key.isBefore(best.key))) {
        best = e;
      }
    }
    return best;
  }
}
