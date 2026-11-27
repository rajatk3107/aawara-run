import 'package:intl/intl.dart';

import 'progress_engine.dart';

enum TrophyKind { first, distance, count, dayStreak, weekStreak, timeOfDay }

/// A trophy you can earn once.
class TrophyDef {
  const TrophyDef(
    this.id,
    this.title,
    this.description,
    this.kind,
    this.target,
  );

  final String id;
  final String title;
  final String description;
  final TrophyKind kind;

  /// Metres for firsts and distance, a count, days or weeks for streaks,
  /// 1 for time of day.
  final double target;
}

/// Where you stand on one trophy.
class TrophyStatus {
  const TrophyStatus({
    required this.def,
    required this.current,
    this.earnedAt,
    this.activityId,
  });

  final TrophyDef def;

  /// Best so far in the trophy's unit (see [TrophyDef.target]).
  final double current;
  final DateTime? earnedAt;

  /// The activity that crossed the line.
  final String? activityId;

  bool get earned => earnedAt != null;
  double get progress =>
      earned ? 1 : (current / def.target).clamp(0, 1).toDouble();
}

/// A badge earned in one calendar month (they come back every month).
class MonthlyBadge {
  const MonthlyBadge({
    required this.id,
    required this.title,
    required this.month,
    required this.earnedAt,
    this.activityId,
  });

  final String id;
  final String title;

  /// First day of the month.
  final DateTime month;
  final DateTime earnedAt;
  final String? activityId;
}

/// This month's progress toward a monthly badge.
class MonthlyGoal {
  const MonthlyGoal(this.title, this.current, this.target);

  final String title;
  final double current;
  final double target;

  bool get done => current >= target;
  double get progress => (current / target).clamp(0, 1).toDouble();
}

class TrophyCase {
  const TrophyCase({
    required this.trophies,
    required this.monthly,
    required this.thisMonth,
  });

  /// Every catalog trophy, in catalog order.
  final List<TrophyStatus> trophies;

  /// Monthly badges earned, newest first.
  final List<MonthlyBadge> monthly;
  final List<MonthlyGoal> thisMonth;

  int get earnedCount => trophies.where((t) => t.earned).length;
}

enum _Monthly {
  km50('50k', '50K', '50 km this month', 50000),
  km100('100k', '100K', '100 km this month', 100000),
  ten('10x', '10 activities', '10 activities this month', 10),
  climb('500m', '500 m climb', '500 m climb this month', 500);

  const _Monthly(this.suffix, this.badge, this.goal, this.target);
  final String suffix;
  final String badge;
  final String goal;
  final double target;
}

/// Trophies earned from your own history. Nothing is stored: deleting an
/// activity simply moves a trophy to the next activity that qualifies.
abstract final class TrophyEngine {
  static const catalog = <TrophyDef>[
    TrophyDef(
      'first-activity',
      'First activity',
      'Record your first activity',
      TrophyKind.count,
      1,
    ),
    TrophyDef(
      'first-5k',
      'First 5K',
      'Run 5 km in one go',
      TrophyKind.first,
      5000,
    ),
    TrophyDef(
      'first-10k',
      'First 10K',
      'Run 10 km in one go',
      TrophyKind.first,
      10000,
    ),
    TrophyDef(
      'first-half',
      'First half marathon',
      'Run 21.1 km in one go',
      TrophyKind.first,
      21097.5,
    ),
    TrophyDef(
      'first-marathon',
      'First marathon',
      'Run 42.2 km in one go',
      TrophyKind.first,
      42195,
    ),
    TrophyDef(
      'total-50',
      '50 km total',
      'Cover 50 km in all',
      TrophyKind.distance,
      50000,
    ),
    TrophyDef(
      'total-100',
      '100 km total',
      'Cover 100 km in all',
      TrophyKind.distance,
      100000,
    ),
    TrophyDef(
      'total-250',
      '250 km total',
      'Cover 250 km in all',
      TrophyKind.distance,
      250000,
    ),
    TrophyDef(
      'total-500',
      '500 km total',
      'Cover 500 km in all',
      TrophyKind.distance,
      500000,
    ),
    TrophyDef(
      'total-1000',
      '1,000 km total',
      'Cover 1,000 km in all',
      TrophyKind.distance,
      1000000,
    ),
    TrophyDef(
      'count-10',
      '10 activities',
      'Record 10 activities',
      TrophyKind.count,
      10,
    ),
    TrophyDef(
      'count-50',
      '50 activities',
      'Record 50 activities',
      TrophyKind.count,
      50,
    ),
    TrophyDef(
      'count-100',
      '100 activities',
      'Record 100 activities',
      TrophyKind.count,
      100,
    ),
    TrophyDef(
      'days-3',
      '3-day streak',
      'Be active 3 days in a row',
      TrophyKind.dayStreak,
      3,
    ),
    TrophyDef(
      'days-7',
      '7-day streak',
      'Be active 7 days in a row',
      TrophyKind.dayStreak,
      7,
    ),
    TrophyDef(
      'days-30',
      '30-day streak',
      'Be active 30 days in a row',
      TrophyKind.dayStreak,
      30,
    ),
    TrophyDef(
      'weeks-4',
      '4-week streak',
      'Be active every week for 4 weeks',
      TrophyKind.weekStreak,
      4,
    ),
    TrophyDef(
      'weeks-12',
      '12-week streak',
      'Be active every week for 12 weeks',
      TrophyKind.weekStreak,
      12,
    ),
    TrophyDef(
      'early-bird',
      'Early bird',
      'Start between 4 and 6 am',
      TrophyKind.timeOfDay,
      1,
    ),
    TrophyDef(
      'night-owl',
      'Night owl',
      'Start at 9 pm or later',
      TrophyKind.timeOfDay,
      1,
    ),
  ];

  static TrophyCase evaluate(
    List<ActivityFacts> facts, {
    required DateTime now,
  }) {
    final sorted = [...facts]
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final earnedAt = <String, DateTime>{};
    final earnedBy = <String, String?>{};
    void earn(String id, ActivityFacts f) {
      if (earnedAt.containsKey(id)) return;
      earnedAt[id] = f.startedAt;
      earnedBy[id] = f.id;
    }

    var count = 0;
    var total = 0.0;
    var longestRun = 0.0;
    var dayRun = 0, bestDays = 0, weekRun = 0, bestWeeks = 0;
    var early = false, night = false;
    DateTime? lastDay, lastWeek;
    final monthTotals = <DateTime, Map<_Monthly, double>>{};
    final badges = <MonthlyBadge>[];

    for (final f in sorted) {
      final t = f.startedAt;
      count++;
      total += f.distanceMeters;
      if (f.sport.countsTowardRunRecords && f.distanceMeters > longestRun) {
        longestRun = f.distanceMeters;
      }

      final day = DateTime(t.year, t.month, t.day);
      if (day != lastDay) {
        final expected = lastDay == null
            ? null
            : DateTime(lastDay.year, lastDay.month, lastDay.day + 1);
        dayRun = day == expected ? dayRun + 1 : 1;
        lastDay = day;
      }
      if (dayRun > bestDays) bestDays = dayRun;

      final week = ProgressEngine.mondayOf(t);
      if (week != lastWeek) {
        final expected = lastWeek == null
            ? null
            : DateTime(lastWeek.year, lastWeek.month, lastWeek.day + 7);
        weekRun = week == expected ? weekRun + 1 : 1;
        lastWeek = week;
      }
      if (weekRun > bestWeeks) bestWeeks = weekRun;

      if (t.hour >= 4 && t.hour < 6) early = true;
      if (t.hour >= 21) night = true;

      for (final d in catalog) {
        final reached = switch (d.kind) {
          TrophyKind.first =>
            f.sport.countsTowardRunRecords && f.distanceMeters >= d.target,
          TrophyKind.distance => total >= d.target,
          TrophyKind.count => count >= d.target,
          TrophyKind.dayStreak => dayRun >= d.target,
          TrophyKind.weekStreak => weekRun >= d.target,
          TrophyKind.timeOfDay => d.id == 'early-bird' ? early : night,
        };
        if (reached) earn(d.id, f);
      }

      final month = DateTime(t.year, t.month);
      final sums = monthTotals.putIfAbsent(month, () => {});
      for (final m in _Monthly.values) {
        final before = sums[m] ?? 0;
        final after =
            before +
            switch (m) {
              _Monthly.km50 || _Monthly.km100 => f.distanceMeters,
              _Monthly.ten => 1,
              _Monthly.climb => f.elevationGain,
            };
        sums[m] = after;
        if (before < m.target && after >= m.target) {
          badges.add(
            MonthlyBadge(
              id: '${DateFormat('yyyy-MM').format(month)}-${m.suffix}',
              title: '${DateFormat('MMMM').format(month)} ${m.badge}',
              month: month,
              earnedAt: t,
              activityId: f.id,
            ),
          );
        }
      }
    }

    double current(TrophyDef d) => switch (d.kind) {
      TrophyKind.first => longestRun,
      TrophyKind.distance => total,
      TrophyKind.count => count.toDouble(),
      TrophyKind.dayStreak => bestDays.toDouble(),
      TrophyKind.weekStreak => bestWeeks.toDouble(),
      TrophyKind.timeOfDay => (d.id == 'early-bird' ? early : night) ? 1 : 0,
    };

    final thisMonth = monthTotals[DateTime(now.year, now.month)] ?? const {};
    return TrophyCase(
      trophies: [
        for (final d in catalog)
          TrophyStatus(
            def: d,
            current: current(d),
            earnedAt: earnedAt[d.id],
            activityId: earnedBy[d.id],
          ),
      ],
      monthly: badges.reversed.toList(),
      thisMonth: [
        for (final m in _Monthly.values)
          MonthlyGoal(m.goal, thisMonth[m] ?? 0, m.target),
      ],
    );
  }

  /// Titles of the trophies and monthly badges [activityId] earned.
  static List<String> earnedBy(TrophyCase c, String activityId) => [
    for (final t in c.trophies)
      if (t.activityId == activityId) t.def.title,
    for (final b in c.monthly.reversed)
      if (b.activityId == activityId) b.title,
  ];
}
