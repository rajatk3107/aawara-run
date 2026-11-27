import 'package:aawara_run/domain/engines/track_builder.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('restoreAnnotated keeps the stored distance and moving time exactly', () {
    final t0 = DateTime(2026, 11, 1, 7);
    GpsPoint p(int s) => GpsPoint(lat: 12.97 + s * 1e-5, lon: 77.59, timestamp: t0.add(Duration(seconds: s)));
    final stored = [
      TrackPoint(point: p(0), cumulativeMeters: 0, elapsed: Duration.zero, moving: Duration.zero),
      TrackPoint(point: p(1), cumulativeMeters: 0, elapsed: const Duration(seconds: 1), moving: const Duration(seconds: 1)),
      TrackPoint(point: p(2), cumulativeMeters: 6.6, elapsed: const Duration(seconds: 2), moving: const Duration(seconds: 2)),
    ];
    final b = TrackBuilder()..restoreAnnotated(stored);
    expect(b.pointCount, 3);
    expect(b.distanceMeters, 6.6);
    expect(b.moving, const Duration(seconds: 2));
    expect(b.points[1].cumulativeMeters, 0);
  });

  test('restoreAnnotated with no points leaves an empty track', () {
    final b = TrackBuilder()..restoreAnnotated(const []);
    expect(b.pointCount, 0);
    expect(b.distanceMeters, 0);
  });
}
