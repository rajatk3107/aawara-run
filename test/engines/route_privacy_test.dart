import 'package:aawara_run/domain/engines/route_privacy.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

/// A straight track of [meters] with a point every 10 m.
List<TrackPoint> track(double meters) => [
      for (var m = 0.0; m <= meters; m += 10)
        TrackPoint(
          point: GpsPoint(
            lat: 12.97 + m / 111000,
            lon: 77.59,
            timestamp: DateTime(2026, 11, 1, 7).add(Duration(seconds: m ~/ 3)),
          ),
          cumulativeMeters: m,
          elapsed: Duration(seconds: m ~/ 3),
          moving: Duration(seconds: m ~/ 3),
        ),
    ];

void main() {
  test('hides the first and last stretch of the route', () {
    final t = track(2000);
    final visible = visibleRoute(t, hideStartMeters: 200, hideEndMeters: 200);
    final startLat = 12.97 + 200 / 111000;
    final endLat = 12.97 + 1800 / 111000;
    expect(visible.first.$1, greaterThanOrEqualTo(startLat - 1e-9));
    expect(visible.last.$1, lessThanOrEqualTo(endLat + 1e-9));
    for (var i = 1; i < visible.length; i++) {
      expect(visible[i].$1, greaterThan(visible[i - 1].$1));
    }
  });

  test('no hide distance keeps every point', () {
    final t = track(1000);
    expect(visibleRoute(t).length, t.length);
  });

  test('hiding more than the whole run leaves nothing', () {
    expect(
        visibleRoute(track(2000), hideStartMeters: 1500, hideEndMeters: 1500),
        isEmpty);
  });

  test('visibleTrack trims exactly like visibleRoute and keeps the times',
      () {
    final t = track(2000);
    final pts = visibleTrack(t, hideStartMeters: 200, hideEndMeters: 300);
    final route = visibleRoute(t, hideStartMeters: 200, hideEndMeters: 300);
    expect(pts.map((p) => (p.lat, p.lon)), route);
    expect(pts.first.cumulativeMeters, greaterThanOrEqualTo(200));
    expect(pts.last.cumulativeMeters, lessThanOrEqualTo(1700));
    expect(visibleTrack(t, hideStartMeters: 1500, hideEndMeters: 1500),
        isEmpty);
  });
}
