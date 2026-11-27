import 'package:aawara_run/domain/engines/replay_timeline.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

TrackPoint tp(double lat, double meters, int movingS, {int? elapsedS}) =>
    TrackPoint(
      point: GpsPoint(
        lat: lat,
        lon: 77.59,
        timestamp: DateTime(
          2026,
          11,
          3,
          7,
        ).add(Duration(seconds: elapsedS ?? movingS)),
      ),
      cumulativeMeters: meters,
      elapsed: Duration(seconds: elapsedS ?? movingS),
      moving: Duration(seconds: movingS),
    );

void main() {
  final track = [
    tp(12.000, 0, 0),
    tp(12.001, 100, 30),
    tp(12.002, 200, 60),
    tp(12.003, 300, 90),
  ];

  test('an empty or one-point track is empty', () {
    expect(ReplayTimeline(const []).isEmpty, isTrue);
    expect(ReplayTimeline([track.first]).isEmpty, isTrue);
  });

  test('progress 0 is the start and 1 is the finish', () {
    final t = ReplayTimeline(track);
    expect(t.totalMeters, 300);
    expect(t.totalMoving, const Duration(seconds: 90));
    final start = t.at(0);
    expect(start.meters, 0);
    expect(start.lat, 12.000);
    expect(start.index, 0);
    final end = t.at(1);
    expect(end.meters, 300);
    expect(end.moving, const Duration(seconds: 90));
    expect(end.lat, closeTo(12.003, 1e-9));
    expect(end.index, 3);
  });

  test('the middle interpolates position, distance and time', () {
    final f = ReplayTimeline(track).at(0.5); // 45 s of 90
    expect(f.moving, const Duration(seconds: 45));
    expect(f.meters, closeTo(150, 1e-6));
    expect(f.lat, closeTo(12.0015, 1e-9));
    expect(f.index, 1);
    expect(f.paceSecondsPerKm, closeTo(300, 1e-6)); // 45 s per 150 m
  });

  test('a pause (moving time flat) is skipped', () {
    final paused = [
      tp(12.000, 0, 0),
      tp(12.001, 100, 30),
      tp(12.001, 100, 30, elapsedS: 300), // stood still 4.5 min
      tp(12.002, 200, 60, elapsedS: 330),
    ];
    final f = ReplayTimeline(paused).at(0.75); // 45 s moving
    expect(f.meters, closeTo(150, 1e-6));
    expect(f.lat, closeTo(12.0015, 1e-9));
  });

  test('with no moving time the replay runs by distance', () {
    final still = [tp(12.000, 0, 0), tp(12.001, 100, 0), tp(12.002, 200, 0)];
    final f = ReplayTimeline(still).at(0.5);
    expect(f.meters, closeTo(100, 1e-6));
    expect(f.paceSecondsPerKm, 0);
  });

  test('progress outside 0..1 is clamped', () {
    final t = ReplayTimeline(track);
    expect(t.at(-1).meters, 0);
    expect(t.at(2).meters, 300);
  });
}
