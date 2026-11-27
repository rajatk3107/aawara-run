import 'dart:math' as math;

import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/route_matcher.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

void main() {
  const lat0 = 12.9716, lon0 = 77.5946;
  final t0 = DateTime(2026, 11, 1, 7);

  /// A path through [waypoints] (metres north/east of the origin), 1 point
  /// per ~3 m.
  List<GpsPoint> path(List<(double, double)> waypoints, {DateTime? at}) {
    final out = <GpsPoint>[];
    var t = at ?? t0;
    for (var i = 0; i < waypoints.length - 1; i++) {
      final (n0, e0) = waypoints[i];
      final (n1, e1) = waypoints[i + 1];
      final segment = math.sqrt((n1 - n0) * (n1 - n0) + (e1 - e0) * (e1 - e0));
      final count = math.max(1, (segment / 3).ceil());
      for (var k = 0; k < count; k++) {
        final f = k / count;
        final (lat, lon) =
            Geo.offset(lat0, lon0, n0 + (n1 - n0) * f, e0 + (e1 - e0) * f);
        out.add(GpsPoint(lat: lat, lon: lon, timestamp: t));
        t = t.add(const Duration(seconds: 1));
      }
    }
    final (n, e) = waypoints.last;
    final (lat, lon) = Geo.offset(lat0, lon0, n, e);
    out.add(GpsPoint(lat: lat, lon: lon, timestamp: t));
    return out;
  }

  // A 1.6 km rectangular loop: north 500, east 300, south 500, west 300.
  const loop = [(0.0, 0.0), (500.0, 0.0), (500.0, 300.0), (0.0, 300.0), (0.0, 0.0)];

  test('identical routes match', () {
    expect(isSameRoute(path(loop), path(loop)), isTrue);
  });

  test('the same loop run in the opposite direction matches', () {
    expect(isSameRoute(path(loop), path(loop.reversed.toList())), isTrue);
  });

  test('a noisy repeat of the same route matches', () {
    final a = path(loop);
    final b = withNoise(path(loop), jitterMeters: 8, seed: 7);
    expect(isSameRoute(a, b), isTrue);
  });

  test('a different loop from the same start does not match', () {
    const other = [(0.0, 0.0), (0.0, -500.0), (-300.0, -500.0), (-300.0, 0.0), (0.0, 0.0)];
    expect(isSameRoute(path(loop), path(other)), isFalse);
  });

  test('an out-and-back along one side does not match the loop', () {
    const outAndBack = [(0.0, 0.0), (800.0, 0.0), (0.0, 0.0)];
    expect(isSameRoute(path(loop), path(outAndBack)), isFalse);
  });

  test('a much longer run on the same start/end does not match', () {
    const big = [(0.0, 0.0), (700.0, 0.0), (700.0, 300.0), (0.0, 300.0), (0.0, 0.0)];
    expect(isSameRoute(path(loop), path(big)), isFalse);
  });

  test('empty or single-point tracks never match', () {
    expect(isSameRoute(const [], path(loop)), isFalse);
    expect(isSameRoute(path(loop).take(1).toList(), path(loop)), isFalse);
  });

  group('endpointsMatch', () {
    GpsPoint at(double northMeters) => GpsPoint(
          lat: 12.97 + northMeters / 111000,
          lon: 77.59,
          timestamp: DateTime(2026, 11, 1),
        );

    test('same start and end match', () {
      expect(endpointsMatch(at(0), at(2000), at(50), at(2080)), isTrue);
    });

    test('the same route run in reverse matches', () {
      expect(endpointsMatch(at(0), at(2000), at(1990), at(20)), isTrue);
    });

    test('far-apart starts do not match', () {
      expect(endpointsMatch(at(0), at(2000), at(500), at(2000)), isFalse);
    });
  });
}
