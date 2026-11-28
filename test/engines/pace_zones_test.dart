import 'package:aawara_run/domain/engines/pace_zones.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

/// Points every second; [secPerKm] may change along the way.
List<TrackPoint> run(List<(double meters, double secPerKm)> parts) {
  final t0 = DateTime(2026, 11, 1, 7);
  final out = <TrackPoint>[];
  var m = 0.0, ms = 0;
  out.add(
    TrackPoint(
      point: GpsPoint(lat: 0, lon: 0, timestamp: t0),
      cumulativeMeters: 0,
      elapsed: Duration.zero,
      moving: Duration.zero,
    ),
  );
  for (final (meters, pace) in parts) {
    final end = m + meters;
    final step = 1000 / pace; // metres per second
    while (m + step <= end + 1e-9) {
      m += step;
      ms += 1000;
      out.add(
        TrackPoint(
          point: GpsPoint(
            lat: 0,
            lon: 0,
            timestamp: t0.add(Duration(milliseconds: ms)),
          ),
          cumulativeMeters: m,
          elapsed: Duration(milliseconds: ms),
          moving: Duration(milliseconds: ms),
        ),
      );
    }
  }
  return out;
}

void main() {
  test('zone bounds around a 5:00 threshold', () {
    final b = PaceZones.bounds(300);
    expect(b, hasLength(6));
    expect(b[0].$2, double.infinity);
    expect(b[0].$1, closeTo(300 / 0.78, 0.01));
    expect(b[3].$1, closeTo(300 / 1.01, 0.01));
    expect(b[3].$2, closeTo(300 / 0.94, 0.01));
    expect(b[5].$1, 0);
  });

  test('a steady easy run sits in one zone', () {
    final t = run([(3000, 360)]);
    final z = PaceZones.timeIn(t, 300);
    expect(z[1], t.last.moving); // 6:00 is 83% → zone 2
    expect(t.last.moving.inSeconds, closeTo(1080, 1));
    expect(z.where((d) => d > Duration.zero), hasLength(1));
  });

  test('zone times add up to the moving time', () {
    final t = run([(1000, 360), (800, 280), (400, 240), (1000, 420)]);
    final z = PaceZones.timeIn(t, 300);
    expect(z.fold<Duration>(Duration.zero, (a, b) => a + b), t.last.moving);
    expect(z[5], greaterThan(Duration.zero)); // 4:00 is 125% → zone 6
  });

  test('an empty track has no time in any zone', () {
    expect(PaceZones.timeIn(const [], 300), List.filled(6, Duration.zero));
  });
}
