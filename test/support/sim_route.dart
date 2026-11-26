import 'dart:math' as math;

import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/models/gps_point.dart';

/// Deterministic GPS route generators for tests.
///
/// Every generator produces points at a fixed cadence with exact known
/// distances, so expected analytics can be asserted numerically.
class SimRoute {
  SimRoute({
    required this.startLat,
    required this.startLon,
    this.accuracy = 5.0,
    this.altitude = 10.0,
  });

  final double startLat;
  final double startLon;
  final double accuracy;
  final double altitude;

  /// A straight line of [meters] at [paceSecondsPerKm], sampled every
  /// [sampleSeconds].
  List<GpsPoint> straight({
    required double meters,
    double paceSecondsPerKm = 300,
    int sampleSeconds = 1,
    double bearingDegrees = 0,
    DateTime? startAt,
  }) {
    final speed = 1000.0 / paceSecondsPerKm; // m/s
    final totalSeconds = (meters / speed).round();
    final start = startAt ?? DateTime(2026, 1, 1, 8);
    final points = <GpsPoint>[];

    for (var t = 0; t <= totalSeconds; t += sampleSeconds) {
      final travelled = speed * t;
      final (lat, lon) = _offsetBearing(
        startLat,
        startLon,
        travelled,
        bearingDegrees,
      );
      points.add(
        GpsPoint(
          lat: lat,
          lon: lon,
          timestamp: start.add(Duration(seconds: t)),
          altitude: altitude,
          accuracy: accuracy,
          speed: speed,
        ),
      );
    }
    return points;
  }

  /// A closed circular loop of [radiusMeters], repeated [laps] times.
  List<GpsPoint> circle({
    required double radiusMeters,
    int laps = 1,
    double paceSecondsPerKm = 300,
    int sampleSeconds = 1,
    DateTime? startAt,
  }) {
    final circumference = 2 * math.pi * radiusMeters;
    final speed = 1000.0 / paceSecondsPerKm;
    final totalMeters = circumference * laps;
    final totalSeconds = (totalMeters / speed).round();
    final start = startAt ?? DateTime(2026, 1, 1, 8);
    final points = <GpsPoint>[];

    for (var t = 0; t <= totalSeconds; t += sampleSeconds) {
      final travelled = speed * t;
      final angle = (travelled / circumference) * 2 * math.pi;
      // Circle centred so that the runner starts at (startLat, startLon).
      final north = radiusMeters * (1 - math.cos(angle));
      final east = radiusMeters * math.sin(angle);
      final (lat, lon) = Geo.offset(startLat, startLon, north, east);
      points.add(
        GpsPoint(
          lat: lat,
          lon: lon,
          timestamp: start.add(Duration(seconds: t)),
          altitude: altitude,
          accuracy: accuracy,
          speed: speed,
        ),
      );
    }
    return points;
  }

  /// A rectangle loop: out [a] metres, across [b] metres, back, and across.
  List<GpsPoint> rectangle({
    required double aMeters,
    required double bMeters,
    int laps = 1,
    double paceSecondsPerKm = 300,
    int sampleSeconds = 1,
    DateTime? startAt,
  }) {
    final perimeter = 2 * (aMeters + bMeters);
    final speed = 1000.0 / paceSecondsPerKm;
    final totalMeters = perimeter * laps;
    final totalSeconds = (totalMeters / speed).round();
    final start = startAt ?? DateTime(2026, 1, 1, 8);
    final points = <GpsPoint>[];

    for (var t = 0; t <= totalSeconds; t += sampleSeconds) {
      final travelled = speed * t;
      final (north, east) = _rectOffset(travelled, aMeters, bMeters);
      final (lat, lon) = Geo.offset(startLat, startLon, north, east);
      points.add(
        GpsPoint(
          lat: lat,
          lon: lon,
          timestamp: start.add(Duration(seconds: t)),
          altitude: altitude,
          accuracy: accuracy,
          speed: speed,
        ),
      );
    }
    return points;
  }

  (double, double) _rectOffset(double travelled, double a, double b) {
    final perimeter = 2 * (a + b);
    var d = travelled % perimeter;
    if (d <= a) return (d, 0);
    d -= a;
    if (d <= b) return (a, d);
    d -= b;
    if (d <= a) return (a - d, b);
    d -= a;
    return (0.0, b - d);
  }

  (double, double) _offsetBearing(
    double lat,
    double lon,
    double meters,
    double bearingDegrees,
  ) {
    final rad = bearingDegrees * math.pi / 180;
    final north = meters * math.cos(rad);
    final east = meters * math.sin(rad);
    return Geo.offset(lat, lon, north, east);
  }
}

/// Injects GPS noise into a clean route.
List<GpsPoint> withNoise(
  List<GpsPoint> points, {
  double jitterMeters = 3.0,
  int seed = 42,
  double? accuracy,
}) {
  final rng = math.Random(seed);
  return points.map((p) {
    final north = (rng.nextDouble() - 0.5) * 2 * jitterMeters;
    final east = (rng.nextDouble() - 0.5) * 2 * jitterMeters;
    final (lat, lon) = Geo.offset(p.lat, p.lon, north, east);
    return GpsPoint(
      lat: lat,
      lon: lon,
      timestamp: p.timestamp,
      altitude: p.altitude,
      accuracy: accuracy ?? p.accuracy,
      speed: p.speed,
      bearing: p.bearing,
    );
  }).toList();
}

/// Inserts a single wild GPS jump at [index].
List<GpsPoint> withJump(
  List<GpsPoint> points,
  int index, {
  double meters = 400,
}) {
  final out = [...points];
  final p = out[index];
  final (lat, lon) = Geo.offset(p.lat, p.lon, meters, meters);
  out[index] = GpsPoint(
    lat: lat,
    lon: lon,
    timestamp: p.timestamp,
    altitude: p.altitude,
    accuracy: p.accuracy,
    speed: p.speed,
  );
  return out;
}

/// Removes points in [from, to] to simulate a signal loss.
List<GpsPoint> withOutage(List<GpsPoint> points, int from, int to) {
  return [
    ...points.sublist(0, from),
    ...points.sublist(to),
  ];
}
