import 'package:aawara_run/domain/engines/progress_engine.dart';
import 'package:aawara_run/domain/engines/stats_engine.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

ActivityFacts f(
  DateTime at,
  double km, {
  SportType sport = SportType.run,
  double climb = 0,
  int minutes = 30,
}) => ActivityFacts(
  startedAt: at,
  distanceMeters: km * 1000,
  moving: Duration(minutes: minutes),
  elevationGain: climb,
  sport: sport,
);

void main() {
  final now = DateTime(2026, 11, 27, 18);

  test('no activities gives zeros everywhere', () {
    final s = StatsEngine.compute(const [], now: now);
    expect(s.last4Weeks.count, 0);
    expect(s.thisYear.meters, 0);
    expect(s.allTime.totals.moving, Duration.zero);
    expect(s.allTime.longestMeters, 0);
    expect(s.allTime.bestWeek, isNull);
    expect(s.allTime.longestDayStreak, 0);
  });

  test('last 4 weeks is the 28 days ending today', () {
    final s = StatsEngine.compute([
      f(DateTime(2026, 10, 31, 7), 5), // first day of the window
      f(DateTime(2026, 10, 30, 23), 7), // one day too early
      f(DateTime(2026, 11, 27, 6), 3),
    ], now: now);
    expect(s.last4Weeks.count, 2);
    expect(s.last4Weeks.meters, 8000);
  });

  test('this year excludes last December and the sport filter applies', () {
    final facts = [
      f(DateTime(2025, 12, 31, 7), 10),
      f(DateTime(2026, 1, 1, 7), 4),
      f(DateTime(2026, 6, 1, 7), 20, sport: SportType.ride, climb: 300),
    ];
    final all = StatsEngine.compute(facts, now: now);
    expect(all.thisYear.count, 2);
    expect(all.thisYear.climb, 300);
    final runs = StatsEngine.compute(facts, now: now, sport: SportType.run);
    expect(runs.thisYear.meters, 4000);
    expect(runs.allTime.totals.count, 2);
  });

  test('all time finds the longest, biggest climb, best week and month', () {
    final s = StatsEngine.compute([
      f(DateTime(2026, 9, 1, 7), 5, climb: 40), // Tue
      f(DateTime(2026, 9, 3, 7), 8), // same week → 13 km
      f(DateTime(2026, 9, 20, 7), 12, climb: 120), // Sun, its own week
      f(DateTime(2026, 10, 5, 7), 6),
    ], now: now);
    expect(s.allTime.longestMeters, 12000);
    expect(s.allTime.biggestClimb, 120);
    expect(s.allTime.bestWeekMeters, 13000);
    expect(s.allTime.bestWeek, DateTime(2026, 8, 31));
    expect(s.allTime.bestMonthMeters, 25000);
    expect(s.allTime.bestMonth, DateTime(2026, 9));
  });

  test('the longest day streak runs across a month boundary', () {
    final streak = StatsEngine.longestDayStreak([
      f(DateTime(2026, 10, 30, 7), 3),
      f(DateTime(2026, 10, 31, 7), 3),
      f(DateTime(2026, 10, 31, 19), 3), // two on one day count once
      f(DateTime(2026, 11, 1, 7), 3),
      f(DateTime(2026, 11, 3, 7), 3),
    ]);
    expect(streak, 3);
  });
}
