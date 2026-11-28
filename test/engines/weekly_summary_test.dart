import 'package:aawara_run/domain/engines/progress_engine.dart';
import 'package:aawara_run/domain/engines/weekly_summary.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

ActivityFacts _f(DateTime at, double km, {SportType sport = SportType.run}) =>
    ActivityFacts(
      startedAt: at,
      distanceMeters: km * 1000,
      moving: const Duration(minutes: 30),
      elevationGain: 0,
      sport: sport,
    );

void main() {
  // Week of Mon 16 Nov – Sun 22 Nov 2026, and the week of 23–29 Nov.
  final before = [
    _f(DateTime(2026, 11, 17, 7), 10),
    _f(DateTime(2026, 11, 19, 7), 11),
  ];
  final last = [
    _f(DateTime(2026, 11, 23, 7), 5),
    _f(DateTime(2026, 11, 25, 7), 6),
    _f(DateTime(2026, 11, 27, 7), 6.5),
    _f(DateTime(2026, 11, 29, 23, 30), 6), // Sunday late: still that week
  ];

  test('fires next Monday at 08:00 with last week against the one before', () {
    final m = WeeklySummary.compute([
      ...before,
      ...last,
    ], now: DateTime(2026, 11, 28, 12))!;
    expect(m.fireAt, DateTime(2026, 11, 30, 8));
    expect(m.body, 'Last week: 4 runs, 23.5 km, +12% vs the week before');
  });

  test('on Monday before 08:00 it is today; after, next week', () {
    final facts = [...before, ...last];
    expect(
      WeeklySummary.compute(facts, now: DateTime(2026, 11, 30, 7, 59))!.fireAt,
      DateTime(2026, 11, 30, 8),
    );
    final after = WeeklySummary.compute([
      ...facts,
      _f(DateTime(2026, 11, 30, 7), 4),
    ], now: DateTime(2026, 11, 30, 8, 1))!;
    expect(after.fireAt, DateTime(2026, 12, 7, 8));
    expect(after.body, 'Last week: 1 run, 4.0 km, -83% vs the week before');
  });

  test('a mixed week says activities; miles mode says mi', () {
    final m = WeeklySummary.compute(
      [
        _f(DateTime(2026, 11, 24, 7), 20, sport: SportType.ride),
        _f(DateTime(2026, 11, 25, 7), 5),
      ],
      now: DateTime(2026, 11, 28),
      useMiles: true,
    )!;
    expect(m.body, 'Last week: 2 activities, 15.5 mi');
  });

  test('a quiet week after an active one nudges', () {
    final m = WeeklySummary.compute(before, now: DateTime(2026, 11, 28))!;
    expect(
      m.body,
      'No activities last week (21.0 km the week before). Time for a run?',
    );
  });

  test('two quiet weeks: nothing to send', () {
    expect(
      WeeklySummary.compute([
        _f(DateTime(2026, 10, 1), 5),
      ], now: DateTime(2026, 11, 28)),
      isNull,
    );
  });
}
