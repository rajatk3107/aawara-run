import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/activity_filter.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 27, 18);

  bool m(ActivityFilter f,
          {String name = 'Morning Run',
          String? description,
          SportType sport = SportType.run,
          double km = 5,
          DateTime? at,
          ActivityTag? tag}) =>
      f.matches(
        name: name,
        description: description,
        sport: sport,
        distanceMeters: km * 1000,
        startedAt: at ?? DateTime(2026, 11, 20, 7),
        tag: tag,
        now: now,
      );

  test('an empty filter matches everything and is inactive', () {
    const f = ActivityFilter();
    expect(f.isActive, isFalse);
    expect(m(f), isTrue);
  });

  test('the query matches name or description, ignoring case and spaces', () {
    const f = ActivityFilter(query: '  TEMPO ');
    expect(f.isActive, isTrue);
    expect(m(f, name: 'Tempo Tuesday'), isTrue);
    expect(m(f, name: 'Easy', description: 'felt like a tempo'), isTrue);
    expect(m(f, name: 'Easy'), isFalse);
  });

  test('distance bands include their lower bound', () {
    const five = ActivityFilter(distance: DistanceBand.from5to10);
    expect(m(five, km: 5), isTrue);
    expect(m(five, km: 9.99), isTrue);
    expect(m(five, km: 10), isFalse);
    expect(m(const ActivityFilter(distance: DistanceBand.under5), km: 4.9), isTrue);
    expect(m(const ActivityFilter(distance: DistanceBand.from10to21), km: 21.0975),
        isFalse);
    expect(m(const ActivityFilter(distance: DistanceBand.over21), km: 21.0975), isTrue);
  });

  test('date windows', () {
    const month = ActivityFilter(date: DateWindow.thisMonth);
    expect(m(month, at: DateTime(2026, 11, 1)), isTrue);
    expect(m(month, at: DateTime(2026, 10, 31, 23, 59)), isFalse);
    const three = ActivityFilter(date: DateWindow.last3Months);
    expect(m(three, at: DateTime(2026, 9, 1)), isTrue);
    expect(m(three, at: DateTime(2026, 8, 31)), isFalse);
    const year = ActivityFilter(date: DateWindow.thisYear);
    expect(m(year, at: DateTime(2026, 1, 1)), isTrue);
    expect(m(year, at: DateTime(2025, 12, 31)), isFalse);
  });

  test('sport and tag', () {
    const ride = ActivityFilter(sport: SportType.ride);
    expect(m(ride, sport: SportType.ride), isTrue);
    expect(m(ride), isFalse);
    const race = ActivityFilter(tag: ActivityTag.race);
    expect(m(race, tag: ActivityTag.race), isTrue);
    expect(m(race), isFalse);
  });

  test('copyWith can clear a choice', () {
    const f = ActivityFilter(sport: SportType.ride, tag: ActivityTag.race);
    expect(f.copyWith(clearSport: true).sport, isNull);
    expect(f.copyWith(clearTag: true).tag, isNull);
    expect(f.copyWith(query: 'x').sport, SportType.ride);
  });

  test('in miles the distance bands are miles', () {
    expect(DistanceBand.under5.labelFor(useMiles: true), 'Under 3 mi');
    expect(DistanceBand.under5.labelFor(useMiles: false), 'Under 5 km');
    const f = ActivityFilter(distance: DistanceBand.under5);
    bool miles(double km) => f.matches(
          name: 'Run',
          sport: SportType.run,
          distanceMeters: km * 1000,
          startedAt: DateTime(2026, 11, 20),
          now: now,
          useMiles: true,
        );
    expect(miles(4.5), isTrue); // 2.8 mi
    expect(miles(4.9), isFalse); // 3.04 mi
  });
}
