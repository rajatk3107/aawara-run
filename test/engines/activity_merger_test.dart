import 'package:aawara_run/domain/engines/activity_merger.dart';
import 'package:aawara_run/domain/engines/track_builder.dart';
import 'package:aawara_run/domain/models/activity.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

final _sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

/// A recorded track: [meters] at 6:00/km from [start], a fix every 2 s.
List<TrackPoint> _track(DateTime start, double meters, {double bearing = 0}) {
  final b = TrackBuilder();
  for (final p in _sim.straight(
    meters: meters,
    paceSecondsPerKm: 360,
    startAt: start,
    sampleSeconds: 2,
    bearingDegrees: bearing,
  )) {
    b.add(p);
  }
  return b.points;
}

MergeInput _gps(
  String id,
  DateTime start,
  double meters, {
  List<int?>? hr,
  int calories = 0,
  List<Lap> laps = const [],
}) {
  final t = _track(start, meters);
  return MergeInput(
    id: id,
    start: t.first.timestamp,
    end: t.last.timestamp,
    track: t,
    heartRates: hr ?? const [],
    distanceMeters: t.last.cumulativeMeters,
    moving: t.last.moving,
    calories: calories,
    laps: laps,
  );
}

MergeInput _manual(
  String id,
  DateTime start,
  Duration length,
  double meters, {
  int calories = 0,
}) => MergeInput(
  id: id,
  start: start,
  end: start.add(length),
  distanceMeters: meters,
  moving: length,
  calories: calories,
);

void main() {
  final t0 = DateTime(2026, 11, 27, 7);

  test('duplicates: the fuller track wins and heart rate fills in', () {
    final phone = _gps('phone', t0, 5000, calories: 380);
    // The same run from Strava: fewer points, but with heart rate.
    final full = _track(t0.add(const Duration(seconds: 20)), 4900);
    final sparse = [for (var i = 0; i < full.length; i += 3) full[i]];
    final strava = MergeInput(
      id: 'strava',
      start: sparse.first.timestamp,
      end: sparse.last.timestamp,
      track: sparse,
      heartRates: [for (var i = 0; i < sparse.length; i++) 150 + i % 10],
      distanceMeters: 4900,
      moving: sparse.last.moving,
      calories: 420,
    );
    expect(ActivityMerger.overlaps(phone, strava), isTrue);
    final out = ActivityMerger.merge(phone, [strava]);
    expect(out.joined, isFalse);
    expect(out.track.length, phone.track.length);
    expect(out.distanceMeters, closeTo(phone.distanceMeters, 0.01));
    expect(out.heartRates, hasLength(out.track.length));
    expect(
      out.heartRates.whereType<int>().length,
      greaterThan(out.track.length * 0.8),
    );
    expect(out.calories, 420); // the higher of the two
  });

  test('pieces join with continuous distance and moving time', () {
    final a = _gps('a', t0, 2000, calories: 150);
    // Restarted 5 minutes later, 300 m away.
    final b = _gps(
      'b',
      a.end.add(const Duration(minutes: 5)),
      3000,
      calories: 220,
    );
    expect(ActivityMerger.overlaps(a, b), isFalse);
    final out = ActivityMerger.merge(a, [b]);
    expect(out.joined, isTrue);
    expect(out.track.length, a.track.length + b.track.length);
    expect(
      out.distanceMeters,
      closeTo(a.distanceMeters + b.distanceMeters, 0.5),
    );
    expect(out.moving, a.moving + b.moving); // the gap isn't moving time
    expect(out.start, a.start);
    expect(out.end, b.end);
    expect(out.calories, 370);
    // Distance never goes backwards across the join.
    for (var i = 1; i < out.track.length; i++) {
      expect(
        out.track[i].cumulativeMeters,
        greaterThanOrEqualTo(out.track[i - 1].cumulativeMeters),
      );
    }
    expect(out.track.last.elapsed, b.end.difference(a.start));
  });

  test('two duplicates and a later piece', () {
    final a = _gps('a', t0, 2000);
    final aCopy = _gps('a2', t0.add(const Duration(seconds: 30)), 1900);
    final b = _gps('b', a.end.add(const Duration(minutes: 10)), 1000);
    final out = ActivityMerger.merge(aCopy, [b, a]);
    expect(out.joined, isTrue);
    expect(out.track.length, a.track.length + b.track.length);
  });

  test('all manual: duplicates keep the longest, pieces add up', () {
    final m1 = _manual('m1', t0, const Duration(minutes: 30), 5000);
    final m2 = _manual(
      'm2',
      t0.add(const Duration(minutes: 1)),
      const Duration(minutes: 32),
      5200,
    );
    final dup = ActivityMerger.merge(m1, [m2]);
    expect(dup.track, isEmpty);
    expect(dup.distanceMeters, 5200);
    expect(dup.moving, const Duration(minutes: 32));

    final later = _manual(
      'm3',
      t0.add(const Duration(hours: 2)),
      const Duration(minutes: 20),
      3000,
      calories: 100,
    );
    final both = ActivityMerger.merge(
      _manual('m1', t0, const Duration(minutes: 30), 5000, calories: 300),
      [later],
    );
    expect(both.distanceMeters, 8000);
    expect(both.moving, const Duration(minutes: 50));
    expect(both.calories, 400);
    expect(both.start, t0);
    expect(both.end, later.end);
  });

  test('manual duplicates of equal length keep the longer distance', () {
    final a = _manual('a', t0, const Duration(minutes: 30), 5000);
    final b = _manual(
      'b',
      t0.add(const Duration(minutes: 1)),
      const Duration(minutes: 30),
      5100,
    );
    expect(ActivityMerger.merge(a, [b]).distanceMeters, 5100);
  });

  test('a manual entry next to a GPS run adds no numbers', () {
    final run = _gps('run', t0, 3000);
    final note = _manual(
      'note',
      t0.add(const Duration(hours: 3)),
      const Duration(minutes: 45),
      9000,
    );
    final out = ActivityMerger.merge(note, [run]);
    expect(out.track.length, run.track.length);
    expect(out.distanceMeters, closeTo(run.distanceMeters, 0.01));
  });

  test('laps carry over, shifted into the joined track', () {
    final a = _gps('a', t0, 2000);
    final bStart = a.end.add(const Duration(minutes: 3));
    final lap = Lap(
      index: 0,
      startTime: bStart,
      endTime: bStart.add(const Duration(minutes: 6)),
      startMeters: 0,
      endMeters: 1000,
      startLat: 0,
      startLon: 0,
      endLat: 0,
      endLon: 0,
      duration: const Duration(minutes: 6),
      elevationGain: 0,
    );
    final b = _gps('b', bStart, 2000, laps: [lap]);
    final out = ActivityMerger.merge(a, [b]);
    expect(out.laps, hasLength(1));
    expect(out.laps.single.startMeters, closeTo(a.distanceMeters, 0.5));
    expect(out.laps.single.endMeters, closeTo(a.distanceMeters + 1000, 0.5));
  });
}
