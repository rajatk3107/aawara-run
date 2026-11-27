import 'package:aawara_run/domain/engines/progress_engine.dart';
import 'package:aawara_run/domain/engines/trophy_engine.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

ActivityFacts f(
  String id,
  DateTime at,
  double meters, {
  SportType sport = SportType.run,
  double climb = 0,
}) => ActivityFacts(
  id: id,
  startedAt: at,
  distanceMeters: meters,
  moving: const Duration(minutes: 30),
  elevationGain: climb,
  sport: sport,
);

void main() {
  final now = DateTime(2026, 11, 27, 18);

  TrophyStatus t(TrophyCase c, String id) =>
      c.trophies.firstWhere((x) => x.def.id == id);

  test('the catalog has the planned trophies with unique ids', () {
    final ids = TrophyEngine.catalog.map((d) => d.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(
      ids,
      containsAll([
        'first-activity',
        'first-5k',
        'total-1000',
        'days-30',
        'weeks-12',
        'early-bird',
        'night-owl',
      ]),
    );
  });

  test('first activity and first 5K are dated by the activity that did it', () {
    final c = TrophyEngine.evaluate([
      f('a', DateTime(2026, 9, 1, 7), 3000),
      f('b', DateTime(2026, 9, 5, 7), 5000),
    ], now: now);
    expect(t(c, 'first-activity').activityId, 'a');
    expect(t(c, 'first-5k').earnedAt, DateTime(2026, 9, 5, 7));
    expect(t(c, 'first-5k').activityId, 'b');
    expect(t(c, 'first-10k').earned, isFalse);
    expect(t(c, 'first-10k').current, 5000);
    expect(t(c, 'first-10k').progress, closeTo(0.5, 1e-9));
  });

  test('thresholds are exact: 4,999 m is not a 5K', () {
    final c = TrophyEngine.evaluate([
      f('a', DateTime(2026, 9, 1), 4999),
    ], now: now);
    expect(t(c, 'first-5k').earned, isFalse);
  });

  test('a ride is no run first but counts toward total distance', () {
    final c = TrophyEngine.evaluate([
      f('r', DateTime(2026, 9, 1), 60000, sport: SportType.ride),
    ], now: now);
    expect(t(c, 'first-5k').earned, isFalse);
    expect(t(c, 'total-50').activityId, 'r');
    expect(t(c, 'total-100').current, 60000);
  });

  test('total distance is earned when the running sum crosses the line', () {
    final c = TrophyEngine.evaluate([
      for (var i = 0; i < 12; i++)
        f('a$i', DateTime(2026, 8, 1 + i * 2, 7), 5000),
    ], now: now);
    expect(t(c, 'total-50').activityId, 'a9');
    expect(t(c, 'count-10').activityId, 'a9');
  });

  test('input order does not matter', () {
    final c = TrophyEngine.evaluate([
      f('late', DateTime(2026, 10, 1), 5000),
      f('early', DateTime(2026, 9, 1), 5000),
    ], now: now);
    expect(t(c, 'first-5k').activityId, 'early');
  });

  test('a 3-day streak is earned on the third day', () {
    final c = TrophyEngine.evaluate([
      f('d1', DateTime(2026, 10, 30, 7), 3000),
      f('d2', DateTime(2026, 10, 31, 7), 3000),
      f('d3', DateTime(2026, 11, 1, 7), 3000),
    ], now: now);
    expect(t(c, 'days-3').activityId, 'd3');
    expect(t(c, 'days-7').current, 3);
  });

  test('a 4-week streak counts Monday weeks', () {
    final c = TrophyEngine.evaluate([
      for (var w = 0; w < 4; w++)
        f('w$w', DateTime(2026, 10, 4 + 7 * w, 7), 3000), // Sundays
    ], now: now);
    expect(t(c, 'weeks-4').activityId, 'w3');
  });

  test('early bird is 4:00–5:59 and night owl is from 21:00', () {
    var c = TrophyEngine.evaluate([
      f('x', DateTime(2026, 9, 1, 3, 59), 3000),
      f('y', DateTime(2026, 9, 2, 20, 59), 3000),
    ], now: now);
    expect(t(c, 'early-bird').earned, isFalse);
    expect(t(c, 'night-owl').earned, isFalse);
    c = TrophyEngine.evaluate([
      f('x', DateTime(2026, 9, 1, 4), 3000),
      f('y', DateTime(2026, 9, 2, 21), 3000),
    ], now: now);
    expect(t(c, 'early-bird').activityId, 'x');
    expect(t(c, 'night-owl').activityId, 'y');
  });

  test(
    'monthly badges are per calendar month, with this month\'s progress',
    () {
      final c = TrophyEngine.evaluate([
        f('o1', DateTime(2026, 10, 2), 30000, climb: 300),
        f('o2', DateTime(2026, 10, 20), 25000, climb: 250),
        f('n1', DateTime(2026, 11, 3), 20000),
      ], now: now);
      final titles = c.monthly.map((b) => b.title).toList();
      expect(titles, contains('October 50K'));
      expect(titles, contains('October 500 m climb'));
      expect(titles, isNot(contains('November 50K')));
      final oct50 = c.monthly.firstWhere((b) => b.title == 'October 50K');
      expect(oct50.activityId, 'o2');
      expect(oct50.month, DateTime(2026, 10));
      final goal = c.thisMonth.firstWhere((g) => g.title == '50 km this month');
      expect(goal.current, 20000);
      expect(goal.target, 50000);
    },
  );

  test('earnedBy lists what one activity earned', () {
    final c = TrophyEngine.evaluate([
      f('a', DateTime(2026, 11, 1, 5), 10000),
    ], now: now);
    expect(
      TrophyEngine.earnedBy(c, 'a'),
      containsAll(['First activity', 'First 5K', 'First 10K', 'Early bird']),
    );
    expect(c.earnedCount, 4);
  });
}
