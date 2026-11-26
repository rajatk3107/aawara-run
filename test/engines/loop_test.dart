import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/loop_detector.dart';
import 'package:aawara_run/domain/models/activity.dart';
import 'package:aawara_run/domain/engines/track_builder.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

/// Runs a route through the builder and loop detector together.
({TrackBuilder track, LoopDetector detector, List<Loop> loops}) detectLoops(
  List<GpsPoint> points, {
  LoopConfig config = const LoopConfig(),
}) {
  final builder = TrackBuilder();
  final detector = LoopDetector(config: config);
  builder.start(points.first.timestamp);
  detector.setStart(
    points.first.lat,
    points.first.lon,
    at: points.first.timestamp,
  );

  final loops = <Loop>[];
  for (final p in points) {
    final tp = builder.add(p);
    if (tp == null) continue;
    final loop = detector.add(tp);
    if (loop != null) loops.add(loop);
  }
  return (track: builder, detector: detector, loops: loops);
}

void main() {
  const lat = 12.9716;
  const lon = 77.5946;
  final sim = SimRoute(startLat: lat, startLon: lon);

  group('Loop detection — genuine loops', () {
    test('detects a single circular loop', () {
      // 1 km circumference circle → radius ≈ 159 m.
      final points = sim.circle(radiusMeters: 159.15, laps: 1);
      final result = detectLoops(points);
      expect(result.loops.length, 1);
      expect(result.loops.first.distanceMeters, closeTo(1000, 60));
    });

    test('detects multiple consecutive loops', () {
      final points = sim.circle(radiusMeters: 159.15, laps: 3);
      final result = detectLoops(points);
      expect(result.loops.length, 3);
      for (final loop in result.loops) {
        expect(loop.distanceMeters, closeTo(1000, 80));
      }
      // Loop indices are sequential.
      expect(result.loops.map((l) => l.index), [1, 2, 3]);
    });

    test('detects loops of different lengths', () {
      final points = sim.rectangle(aMeters: 150, bMeters: 100, laps: 2);
      final result = detectLoops(points);
      expect(result.loops.length, 2);
      // Perimeter = 2*(150+100) = 500 m.
      for (final loop in result.loops) {
        expect(loop.distanceMeters, closeTo(500, 40));
      }
    });

    test('each loop has its own duration and pace', () {
      final points = sim.circle(radiusMeters: 159.15, laps: 2);
      final result = detectLoops(points);
      expect(result.loops.length, 2);
      for (final loop in result.loops) {
        expect(loop.duration.inSeconds, greaterThan(0));
        expect(loop.paceSecondsPerKm, closeTo(300, 40));
      }
    });

    test('loop analytics summarises fastest and slowest', () {
      final points = sim.circle(radiusMeters: 159.15, laps: 3);
      final result = detectLoops(points);
      final analytics = result.detector.analytics();
      expect(analytics.count, 3);
      expect(analytics.fastest, isNotNull);
      expect(analytics.slowest, isNotNull);
      expect(analytics.totalDistanceMeters, closeTo(3000, 200));
    });
  });

  group('Loop detection — false positives', () {
    test('does not detect a loop on a straight out-and-back that never returns',
        () {
      final points = sim.straight(meters: 2000);
      final result = detectLoops(points);
      expect(result.loops, isEmpty);
    });

    test('does not detect a loop when passing near the start without closing',
        () {
      // A route that goes out 300 m, comes back to within 30 m of the start
      // (outside the 20 m radius), then continues away.
      final points = <GpsPoint>[];
      final start = DateTime(2026, 1, 1, 8);
      var t = 0;
      void add(double north, double east) {
        final (la, lo) = Geo.offset(lat, lon, north, east);
        points.add(
          GpsPoint(
            lat: la,
            lon: lo,
            timestamp: start.add(Duration(seconds: t)),
            accuracy: 4,
            speed: 3.3,
          ),
        );
        t += 1;
      }

      // Out to 300 m north.
      for (var d = 0.0; d <= 300; d += 3.3) {
        add(d, 0);
      }
      // Back south, but offset 30 m east so we never enter the radius.
      for (var d = 300.0; d >= 0; d -= 3.3) {
        add(d, 30);
      }
      // Continue away again.
      for (var d = 0.0; d <= 300; d += 3.3) {
        add(d, 30);
      }

      final result = detectLoops(points);
      expect(result.loops, isEmpty);
    });

    test('does not detect a loop from GPS drift at the start', () {
      final points = <GpsPoint>[];
      final start = DateTime(2026, 1, 1, 8);
      for (var i = 0; i < 120; i++) {
        final (la, lo) = Geo.offset(
          lat,
          lon,
          (i.isEven ? 3.0 : -3.0),
          (i % 3 == 0 ? 2.0 : -2.0),
        );
        points.add(
          GpsPoint(
            lat: la,
            lon: lo,
            timestamp: start.add(Duration(seconds: i)),
            accuracy: 6,
            speed: 0.1,
          ),
        );
      }
      final result = detectLoops(points);
      expect(result.loops, isEmpty);
    });

    test('does not detect a loop shorter than the minimum distance', () {
      // 100 m circumference circle — below the 200 m minimum.
      final points = sim.circle(radiusMeters: 15.9, laps: 1);
      final result = detectLoops(points);
      expect(result.loops, isEmpty);
    });

    test('does not detect a loop when the runner never departs far enough', () {
      // 150 m circumference circle — departs only ~48 m, below the 100 m gate.
      final points = sim.circle(radiusMeters: 23.9, laps: 2);
      final result = detectLoops(points);
      expect(result.loops, isEmpty);
    });

    test('ignores poor-accuracy fixes when confirming', () {
      final points = sim.circle(radiusMeters: 159.15, laps: 1);
      // Corrupt the final approach with terrible accuracy.
      final corrupted = [
        ...points.sublist(0, points.length - 20),
        ...points.sublist(points.length - 20).map(
              (p) => GpsPoint(
                lat: p.lat,
                lon: p.lon,
                timestamp: p.timestamp,
                accuracy: 90,
                speed: p.speed,
              ),
            ),
      ];
      final result = detectLoops(corrupted);
      expect(result.loops, isEmpty);
    });

    test('stationary runner at the start does not close a loop', () {
      final points = <GpsPoint>[];
      final start = DateTime(2026, 1, 1, 8);
      // Depart 300 m, come back, then stand still for 2 minutes.
      var t = 0;
      for (var d = 0.0; d <= 300; d += 3.3) {
        final (la, lo) = Geo.offset(lat, lon, d, 0);
        points.add(GpsPoint(
          lat: la,
          lon: lo,
          timestamp: start.add(Duration(seconds: t++)),
          accuracy: 4,
          speed: 3.3,
        ));
      }
      for (var d = 300.0; d >= 0; d -= 3.3) {
        final (la, lo) = Geo.offset(lat, lon, d, 0);
        points.add(GpsPoint(
          lat: la,
          lon: lo,
          timestamp: start.add(Duration(seconds: t++)),
          accuracy: 4,
          speed: 3.3,
        ));
      }
      for (var i = 0; i < 120; i++) {
        final (la, lo) = Geo.offset(lat, lon, 0, 0);
        points.add(GpsPoint(
          lat: la,
          lon: lo,
          timestamp: start.add(Duration(seconds: t++)),
          accuracy: 4,
          speed: 0.0,
        ));
      }
      final result = detectLoops(points);
      // The out-and-back is a valid loop (returns to start), but standing
      // still afterwards must not create additional loops.
      expect(result.loops.length, lessThanOrEqualTo(1));
    });
  });

  group('Loop detection — configuration', () {
    test('disabled detection never fires', () {
      final points = sim.circle(radiusMeters: 159.15, laps: 2);
      final result = detectLoops(
        points,
        config: const LoopConfig(enabled: false),
      );
      expect(result.loops, isEmpty);
    });

    test('larger radius detects a wider return', () {
      final points = sim.circle(radiusMeters: 159.15, laps: 1);
      final result = detectLoops(
        points,
        config: const LoopConfig(radiusMeters: 40),
      );
      expect(result.loops.length, 1);
    });

    test('manual loop recording works as a fallback', () {
      final builder = TrackBuilder();
      final detector = LoopDetector();
      final points = sim.straight(meters: 500);
      builder.start(points.first.timestamp);
      detector.setStart(
        points.first.lat,
        points.first.lon,
        at: points.first.timestamp,
      );
      TrackPoint? last;
      for (final p in points) {
        last = builder.add(p);
      }
      final loop = detector.recordManual(last!);
      expect(loop, isNotNull);
      expect(loop!.autoDetected, isFalse);
      expect(detector.loopCount, 1);
    });

    test('state machine reaches outsideStartRadius after departure', () {
      final builder = TrackBuilder();
      final detector = LoopDetector();
      final points = sim.straight(meters: 300);
      builder.start(points.first.timestamp);
      detector.setStart(
        points.first.lat,
        points.first.lon,
        at: points.first.timestamp,
      );
      for (final p in points) {
        final tp = builder.add(p);
        if (tp != null) detector.add(tp);
      }
      expect(detector.state, LoopState.outsideStartRadius);
    });
  });

  group('Loop + split independence', () {
    test('loop boundaries do not merge with km split boundaries', () {
      // A 1 km loop run twice: 2 loops, and 2 km splits.
      final points = sim.circle(radiusMeters: 159.15, laps: 2);
      final result = detectLoops(points);
      expect(result.loops.length, 2);
      // Splits are computed independently from the same track.
      expect(result.track.distanceMeters, closeTo(2000, 120));
    });
  });
}
