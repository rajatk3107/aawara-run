import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/progress_engine.dart';
import 'package:aawara_run/domain/engines/year_in_review.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

ActivityFacts _f(String id, DateTime at, double km, {double climb = 10}) =>
    ActivityFacts(
      id: id,
      startedAt: at,
      distanceMeters: km * 1000,
      moving: const Duration(minutes: 30),
      elevationGain: climb,
      sport: SportType.run,
    );

void main() {
  const lat0 = 12.9716, lon0 = 77.5946;
  final facts = [
    _f('dec25', DateTime(2025, 12, 30), 50), // the year before
    _f('jan1', DateTime(2026, 1, 3, 7), 5),
    _f('jan2', DateTime(2026, 1, 3, 18), 6), // same day
    _f('mar', DateTime(2026, 3, 10), 21.1),
    _f('jun1', DateTime(2026, 6, 5), 10),
    _f('jun2', DateTime(2026, 6, 20), 15),
    _f('next', DateTime(2027, 1, 2), 8),
  ];
  RoutePointAt park(int i, String id, DateTime at) {
    final (lat, lon) = Geo.offset(lat0, lon0, i * 50.0, 0); // within 1 km
    return (id, lat, lon, at);
  }

  RoutePointAt away(String id, double n, double e, DateTime at) {
    final (lat, lon) = Geo.offset(lat0, lon0, n, e);
    return (id, lat, lon, at);
  }

  final starts = [
    park(0, 'jan1', DateTime(2026, 1, 3, 7)),
    park(1, 'jan2', DateTime(2026, 1, 3, 18)),
    park(2, 'jun2', DateTime(2026, 6, 20)),
    // Across town.
    away('mar', 8000, 8000, DateTime(2026, 3, 10)),
    away('jun1', -9000, 0, DateTime(2026, 6, 5)),
    ('dec25', lat0, lon0, DateTime(2025, 12, 30)),
  ];

  YearStats compute(int year) => YearInReview.compute(
    year: year,
    facts: facts,
    prs: [
      (DateTime(2025, 12, 30), '10K', 3000),
      (DateTime(2026, 3, 10), 'Half', 7200),
      (DateTime(2026, 6, 20), '5K', 1500),
    ],
    trophies: [
      (DateTime(2026, 3, 10), 'Half marathon'),
      (DateTime(2025, 12, 30), 'First 50K'),
    ],
    starts: starts,
  )!;

  test('totals cover the year only', () {
    final y = compute(2026);
    expect(y.count, 5);
    expect(y.distanceMeters, closeTo(57100, 0.1));
    expect(y.moving, const Duration(minutes: 150));
    expect(y.elevationGain, 50);
    expect(y.activeDays, 4);
    expect(y.perMonthMeters, hasLength(12));
    expect(y.perMonthMeters[5], 25000);
  });

  test('best month and longest', () {
    final y = compute(2026);
    expect(y.bestMonth!.$1, DateTime(2026, 6));
    expect(y.bestMonth!.$2, 25000);
    expect(y.longest!.$1, 'mar');
    expect(y.longest!.$2, closeTo(21100, 0.1));
  });

  test('PRs and trophies from that year', () {
    final y = compute(2026);
    expect(y.prs.map((p) => p.$2), ['5K', 'Half']); // newest first
    expect(y.trophies.map((t) => t.$2), ['Half marathon']);
  });

  test('places group starts within about 1 km, busiest first', () {
    final y = compute(2026);
    expect(y.places, hasLength(3));
    expect(y.places.first.count, 3);
    expect(y.places.first.latestActivityId, 'jun2');
    expect(y.places.skip(1).map((p) => p.count), [1, 1]);
  });

  test('a year without activities gives nothing', () {
    expect(
      YearInReview.compute(
        year: 2024,
        facts: facts,
        prs: const [],
        trophies: const [],
        starts: starts,
      ),
      isNull,
    );
  });

  test('years with activities, newest first', () {
    expect(YearInReview.years(facts), [2027, 2026, 2025]);
  });
}

typedef RoutePointAt = (String, double, double, DateTime);
