import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/gps_filter.dart';
import 'package:aawara_run/domain/engines/track_builder.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

/// Feeds points through filter + builder exactly as the controller does.
({double distance, int accepted, int dropped}) run(
  List<GpsPoint> points, {
  GpsFilterConfig config = const GpsFilterConfig(),
}) {
  final filter = GpsFilter(config: config);
  final builder = TrackBuilder();
  builder.start(points.first.timestamp);

  var accepted = 0;
  var dropped = 0;

  for (final p in points) {
    final r = filter.add(p);
    if (r.isAccepted) {
      accepted++;
      builder.add(
        r.point!,
        creditDistance: r.verdict == GpsVerdict.accepted,
      );
    } else {
      dropped++;
    }
  }
  return (distance: builder.distanceMeters, accepted: accepted, dropped: dropped);
}

/// A straight run at [speedMps], sampled every [hz] Hz.
List<GpsPoint> straightRun({
  required double meters,
  double speedMps = 3.0,
  int hz = 1,
  double? platformSpeed,
  double accuracy = 5.0,
}) {
  const lat = 12.9716;
  const lon = 77.5946;
  final start = DateTime(2026, 1, 1, 8);
  final points = <GpsPoint>[];
  final stepSeconds = 1.0 / hz;
  final totalSteps = (meters / (speedMps * stepSeconds)).round();

  for (var i = 0; i <= totalSteps; i++) {
    final travelled = speedMps * stepSeconds * i;
    final (la, lo) = Geo.offset(lat, lon, travelled, 0);
    points.add(
      GpsPoint(
        lat: la,
        lon: lo,
        timestamp: start.add(
          Duration(milliseconds: (stepSeconds * 1000 * i).round()),
        ),
        altitude: 10,
        accuracy: accuracy,
        speed: platformSpeed,
      ),
    );
  }
  return points;
}

void main() {
  group('Distance accuracy — the under-recording regression', () {
    test('1 Hz run with platform speed unavailable records full distance', () {
      // geolocator reports speed 0.0 when Doppler is unavailable. The old
      // filter trusted that and dropped every other fix, losing 50%.
      final points = straightRun(meters: 1000, platformSpeed: 0.0);
      final result = run(points);

      expect(
        result.distance,
        closeTo(1000, 15),
        reason: 'must not under-record when platform speed is 0.0',
      );
    });

    test('1 Hz run with null platform speed records full distance', () {
      final points = straightRun(meters: 1000);
      final result = run(points);
      expect(result.distance, closeTo(1000, 15));
    });

    test('1 Hz run with correct platform speed records full distance', () {
      final points = straightRun(meters: 1000, platformSpeed: 3.0);
      final result = run(points);
      expect(result.distance, closeTo(1000, 15));
    });

    test('slow walk at 1.2 m/s is fully recorded', () {
      final points = straightRun(meters: 300, speedMps: 1.2, platformSpeed: 0.0);
      final result = run(points);
      expect(result.distance, closeTo(300, 12));
    });

    test('fast run at 5 m/s is fully recorded', () {
      final points = straightRun(meters: 2000, speedMps: 5.0, platformSpeed: 0.0);
      final result = run(points);
      expect(result.distance, closeTo(2000, 25));
    });

    test('2 Hz sampling records full distance', () {
      final points = straightRun(meters: 1000, hz: 2, platformSpeed: 0.0);
      final result = run(points);
      expect(result.distance, closeTo(1000, 15));
    });

    test('distance error stays under 2% across speeds', () {
      for (final speed in [1.5, 2.5, 3.0, 4.0, 5.5]) {
        final points = straightRun(
          meters: 1000,
          speedMps: speed,
          platformSpeed: 0.0,
        );
        final result = run(points);
        final error = (result.distance - 1000).abs() / 1000;
        expect(
          error,
          lessThan(0.02),
          reason: 'speed=$speed m/s recorded ${result.distance}m',
        );
      }
    });
  });

  group('Stationary drift is still suppressed', () {
    test('jitter while standing still records almost nothing', () {
      const lat = 12.9716;
      const lon = 77.5946;
      final start = DateTime(2026, 1, 1, 8);
      final points = <GpsPoint>[];

      for (var i = 0; i < 120; i++) {
        // ±1.5 m jitter, well inside the 2 m drift radius.
        final (la, lo) = Geo.offset(
          lat,
          lon,
          (i.isEven ? 1.5 : -1.5),
          (i % 3 == 0 ? 1.0 : -1.0),
        );
        points.add(
          GpsPoint(
            lat: la,
            lon: lo,
            timestamp: start.add(Duration(seconds: i)),
            accuracy: 4,
            speed: 0.0,
          ),
        );
      }

      final result = run(points);
      expect(result.distance, lessThan(10));
    });

    test('a genuine 3 m/s runner is never classified stationary', () {
      final points = straightRun(meters: 600, platformSpeed: 0.0);
      final result = run(points);
      // Every fix after the first should be accepted.
      expect(result.dropped, lessThanOrEqualTo(1));
    });
  });

  group('Outlier rejection still works', () {
    test('a single wild jump does not inflate distance', () {
      final points = straightRun(meters: 1000, platformSpeed: 3.0);
      final jumped = [...points];
      final p = jumped[100];
      final (la, lo) = Geo.offset(p.lat, p.lon, 500, 500);
      jumped[100] = GpsPoint(
        lat: la,
        lon: lo,
        timestamp: p.timestamp,
        accuracy: 5,
        speed: 3.0,
      );

      final result = run(jumped);
      expect(result.distance, closeTo(1000, 40));
    });

    test('terrible accuracy is rejected', () {
      final points = straightRun(meters: 200, accuracy: 120);
      final result = run(points);
      expect(result.distance, lessThan(50));
    });
  });
}
