import 'package:aawara_run/domain/engines/monthly_recap.dart';
import 'package:aawara_run/domain/engines/progress_engine.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

ActivityFacts f(DateTime at, double km, int min, {double elev = 0}) =>
    ActivityFacts(
      startedAt: at,
      distanceMeters: km * 1000,
      moving: Duration(minutes: min),
      elevationGain: elev,
      sport: SportType.run,
    );

void main() {
  final facts = [
    f(DateTime(2026, 11, 3, 7), 5, 30, elev: 20),
    f(DateTime(2026, 11, 3, 19), 2, 12, elev: 5),
    f(DateTime(2026, 11, 15, 7), 10, 60, elev: 40),
    f(DateTime(2026, 10, 20, 7), 7, 40),
    f(DateTime(2026, 12, 1, 7), 3, 18),
  ];

  test('totals, active days and the longest activity for the month', () {
    final r = MonthlyRecap.compute(facts, DateTime(2026, 11));
    expect(r.month, DateTime(2026, 11));
    expect(r.distanceMeters, 17000);
    expect(r.count, 3);
    expect(r.moving, const Duration(minutes: 102));
    expect(r.elevationGain, 65);
    expect(r.activeDays, 2);
    expect(r.longestMeters, 10000);
    expect(r.perDayMeters.length, 30);
    expect(r.perDayMeters[2], 7000);
    expect(r.perDayMeters[14], 10000);
  });

  test('the previous month is summarised for comparison', () {
    final r = MonthlyRecap.compute(facts, DateTime(2026, 11));
    expect(r.previous!.month, DateTime(2026, 10));
    expect(r.previous!.distanceMeters, 7000);
    expect(r.previous!.count, 1);
    expect(r.previous!.previous, isNull);
  });

  test('January compares against December of the year before', () {
    final r = MonthlyRecap.compute(
        [f(DateTime(2025, 12, 31, 7), 4, 20)], DateTime(2026, 1));
    expect(r.previous!.month, DateTime(2025, 12));
    expect(r.previous!.distanceMeters, 4000);
  });

  test('an empty month is all zeros', () {
    final r = MonthlyRecap.compute(const [], DateTime(2026, 2));
    expect(r.distanceMeters, 0);
    expect(r.count, 0);
    expect(r.activeDays, 0);
    expect(r.longestMeters, 0);
    expect(r.perDayMeters, List.filled(28, 0.0));
  });
}
