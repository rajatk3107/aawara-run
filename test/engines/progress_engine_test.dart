import 'package:aawara_run/domain/engines/progress_engine.dart';
import 'package:aawara_run/domain/models/goal.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

ActivityFacts f(DateTime at,
        {double km = 5, int min = 30, double elev = 20, SportType sport = SportType.run}) =>
    ActivityFacts(
      startedAt: at,
      distanceMeters: km * 1000,
      moving: Duration(minutes: min),
      elevationGain: elev,
      sport: sport,
    );

void main() {
  // Thursday 27 Nov 2026, 18:00. Its week starts Monday 23 Nov.
  final now = DateTime(2026, 11, 27, 18);

  group('weekly buckets', () {
    test('empty history gives all-zero Monday buckets ending this week', () {
      final b = ProgressEngine.weekly(const [], ProgressMetric.distance,
          ProgressRange.threeMonths, now: now);
      expect(b, isNotEmpty);
      expect(b.every((x) => x.value == 0), isTrue);
      expect(b.last.weekStart, DateTime(2026, 11, 23));
      expect(b.every((x) => x.weekStart.weekday == DateTime.monday), isTrue);
    });

    test('activities land in their Monday week, per metric', () {
      final facts = [
        f(DateTime(2026, 11, 24, 7), km: 5, min: 30),      // this week
        f(DateTime(2026, 11, 27, 7), km: 10, min: 55),     // this week
        f(DateTime(2026, 11, 22, 7), km: 8, min: 45),      // Sunday → last week
      ];
      final dist = ProgressEngine.weekly(
          facts, ProgressMetric.distance, ProgressRange.oneMonth, now: now);
      expect(dist.last.value, 15000);
      expect(dist[dist.length - 2].value, 8000);
      final count = ProgressEngine.weekly(
          facts, ProgressMetric.count, ProgressRange.oneMonth, now: now);
      expect(count.last.value, 2);
      final time = ProgressEngine.weekly(
          facts, ProgressMetric.time, ProgressRange.oneMonth, now: now);
      expect(time.last.value, 85 * 60);
    });

    test('year to date starts on the Monday on or before 1 January', () {
      final b = ProgressEngine.weekly(const [], ProgressMetric.distance,
          ProgressRange.yearToDate, now: now);
      expect(b.first.weekStart, DateTime(2025, 12, 29));
    });
  });

  test('compare sums the current window and the same-length window before it',
      () {
    final facts = [
      f(DateTime(2026, 11, 20, 7), km: 10),  // within the last 30 days
      f(DateTime(2026, 11, 1, 7), km: 5),    // within the last 30 days
      f(DateTime(2026, 10, 10, 7), km: 7),   // previous 30 days
      f(DateTime(2026, 8, 1, 7), km: 99),    // outside both
    ];
    final (cur, prev) = ProgressEngine.compare(
        facts, ProgressMetric.distance, ProgressRange.oneMonth, now: now);
    expect(cur, 15000);
    expect(prev, 7000);
  });

  group('streak', () {
    test('three consecutive active weeks is a 3-week streak', () {
      final facts = [
        f(DateTime(2026, 11, 25)), f(DateTime(2026, 11, 18)), f(DateTime(2026, 11, 11)),
      ];
      expect(ProgressEngine.streakWeeks(facts, now: now), 3);
    });

    test('a gap resets the streak', () {
      final facts = [f(DateTime(2026, 11, 25)), f(DateTime(2026, 11, 11))];
      expect(ProgressEngine.streakWeeks(facts, now: now), 1);
    });

    test('an empty current week still counts last week\'s streak', () {
      final facts = [f(DateTime(2026, 11, 18)), f(DateTime(2026, 11, 11))];
      expect(ProgressEngine.streakWeeks(facts, now: now), 2);
    });

    test('no activities means no streak', () {
      expect(ProgressEngine.streakWeeks(const [], now: now), 0);
    });
  });

  test('byDay groups activities by calendar day within the range', () {
    final facts = [
      f(DateTime(2026, 11, 24, 7)), f(DateTime(2026, 11, 24, 19)), f(DateTime(2026, 11, 26, 7)),
      f(DateTime(2026, 10, 1, 7)),
    ];
    final days = ProgressEngine.byDay(
        facts, DateTime(2026, 11, 23), DateTime(2026, 11, 29));
    expect(days[DateTime(2026, 11, 24)]!.length, 2);
    expect(days[DateTime(2026, 11, 26)]!.length, 1);
    expect(days.containsKey(DateTime(2026, 10, 1)), isFalse);
  });

  group('goal progress', () {
    final facts = [
      f(DateTime(2026, 11, 24, 7), km: 5, min: 30),
      f(DateTime(2026, 11, 26, 7), km: 7, min: 40),
      f(DateTime(2026, 11, 3, 7), km: 10, min: 60),
      f(DateTime(2026, 2, 3, 7), km: 3, min: 20),
      f(DateTime(2026, 11, 25, 7), km: 30, min: 90, sport: SportType.ride),
    ];

    test('weekly distance for runs only', () {
      const g = Goal(period: GoalPeriod.week, metric: GoalMetric.distance,
          target: 20000, sport: SportType.run);
      final p = ProgressEngine.goalProgress(g, facts, now: now);
      expect(p.done, 12000);
      expect(p.fraction, closeTo(0.6, 1e-9));
      expect(p.periodStart, DateTime(2026, 11, 23));
      expect(p.periodEnd, DateTime(2026, 11, 30));
    });

    test('monthly time across all sports', () {
      const g = Goal(period: GoalPeriod.month, metric: GoalMetric.time, target: 3600 * 10);
      final p = ProgressEngine.goalProgress(g, facts, now: now);
      expect(p.done, (30 + 40 + 60 + 90) * 60);
      expect(p.periodStart, DateTime(2026, 11, 1));
    });

    test('yearly activity count, fraction clamped to 1', () {
      const g = Goal(period: GoalPeriod.year, metric: GoalMetric.runs, target: 2);
      final p = ProgressEngine.goalProgress(g, facts, now: now);
      expect(p.done, 5);
      expect(p.fraction, 1.0);
    });
  });

  test('goal JSON round-trips', () {
    const g = Goal(period: GoalPeriod.month, metric: GoalMetric.distance,
        target: 100000, sport: SportType.trailRun);
    expect(Goal.fromJson(g.toJson()), g);
    const any = Goal(period: GoalPeriod.week, metric: GoalMetric.runs, target: 3);
    expect(Goal.fromJson(any.toJson()), any);
  });
}
