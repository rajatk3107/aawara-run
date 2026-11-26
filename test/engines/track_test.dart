import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/gps_filter.dart';
import 'package:aawara_run/domain/engines/track_builder.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

/// Feeds points through the filter and builder, returning the builder.
TrackBuilder buildTrack(
  List<GpsPoint> points, {
  GpsFilter? filter,
  TrackBuilder? builder,
}) {
  final f = filter ?? GpsFilter();
  final b = builder ?? TrackBuilder();
  b.start(points.first.timestamp);
  for (final p in points) {
    final result = f.add(p);
    if (result.isAccepted) {
      b.add(
        result.point!,
        creditDistance: result.verdict == GpsVerdict.accepted,
      );
    }
  }
  return b;
}

void main() {
  const lat = 12.9716;
  const lon = 77.5946;
  final sim = SimRoute(startLat: lat, startLon: lon);

  group('Geo', () {
    test('haversine matches known short distance', () {
      // 0.001 degrees of latitude ≈ 111.19 m
      final d = Geo.distance(12.0, 77.0, 12.001, 77.0);
      expect(d, closeTo(111.19, 0.5));
    });

    test('bearing north is 0 degrees', () {
      expect(Geo.bearing(12.0, 77.0, 12.01, 77.0), closeTo(0, 0.5));
    });

    test('bearing east is 90 degrees', () {
      expect(Geo.bearing(12.0, 77.0, 12.0, 77.01), closeTo(90, 0.5));
    });

    test('bearingDelta wraps correctly', () {
      expect(Geo.bearingDelta(350, 10), closeTo(20, 0.001));
      expect(Geo.bearingDelta(10, 350), closeTo(20, 0.001));
    });
  });

  group('TrackBuilder distance', () {
    test('straight 1 km measures 1 km within 1%', () {
      final track = buildTrack(sim.straight(meters: 1000));
      expect(track.distanceMeters, closeTo(1000, 10));
    });

    test('straight 5 km measures 5 km within 1%', () {
      final track = buildTrack(sim.straight(meters: 5000));
      expect(track.distanceMeters, closeTo(5000, 50));
    });

    test('straight 10 km measures 10 km within 1%', () {
      final track = buildTrack(sim.straight(meters: 10000));
      expect(track.distanceMeters, closeTo(10000, 100));
    });

    test('moving time matches pace for 5 km at 5:00/km', () {
      final track = buildTrack(
        sim.straight(meters: 5000, paceSecondsPerKm: 300),
      );
      expect(track.moving.inSeconds, closeTo(1500, 15));
    });

    test('average pace is close to configured pace', () {
      final track = buildTrack(
        sim.straight(meters: 5000, paceSecondsPerKm: 300),
      );
      expect(track.averagePace, closeTo(300, 8));
    });
  });

  group('TrackBuilder interpolation', () {
    test('crossingAt returns exact distance and interpolated time', () {
      final track = buildTrack(
        sim.straight(meters: 2000, paceSecondsPerKm: 300),
      );
      final crossing = track.crossingAt(1000);
      expect(crossing, isNotNull);
      expect(crossing!.meters, 1000);
      // 1 km at 5:00/km = 300 s
      expect(crossing.moving.inSeconds, closeTo(300, 3));
    });

    test('crossingAt beyond track returns null', () {
      final track = buildTrack(sim.straight(meters: 500));
      expect(track.crossingAt(1000), isNull);
    });

    test('durationBetween measures a mid-track window', () {
      final track = buildTrack(
        sim.straight(meters: 3000, paceSecondsPerKm: 300),
      );
      final d = track.durationBetween(1000, 2000);
      expect(d, isNotNull);
      expect(d!.inSeconds, closeTo(300, 5));
    });
  });

  group('GpsFilter', () {
    test('rejects a single wild jump', () {
      final clean = sim.straight(meters: 1000);
      final jumped = withJump(clean, 100, meters: 500);
      final track = buildTrack(jumped);
      // Distance must stay near 1 km, not gain 500 m.
      expect(track.distanceMeters, closeTo(1000, 40));
    });

    test('rejects points with terrible accuracy', () {
      final filter = GpsFilter();
      final points = sim.straight(meters: 200);
      filter.add(points.first);
      final bad = GpsPoint(
        lat: points[10].lat,
        lon: points[10].lon,
        timestamp: points[10].timestamp,
        accuracy: 120,
      );
      final result = filter.add(bad);
      expect(result.verdict, GpsVerdict.rejectedAccuracy);
    });

    test('stationary drift does not accumulate distance', () {
      final filter = GpsFilter();
      final builder = TrackBuilder();
      final start = DateTime(2026, 1, 1, 8);
      builder.start(start);

      // 60 seconds of jittering within a 2 m radius.
      for (var i = 0; i < 60; i++) {
        final (la, lo) = Geo.offset(
          lat,
          lon,
          (i.isEven ? 1.5 : -1.5),
          (i % 3 == 0 ? 1.0 : -1.0),
        );
        final p = GpsPoint(
          lat: la,
          lon: lo,
          timestamp: start.add(Duration(seconds: i)),
          accuracy: 4,
          speed: 0.05,
        );
        final r = filter.add(p);
        if (r.isAccepted) {
          builder.add(
            r.point!,
            creditDistance: r.verdict == GpsVerdict.accepted,
          );
        }
      }
      expect(builder.distanceMeters, lessThan(15));
    });

    test('slow walking is still recorded', () {
      // 1.2 m/s ≈ 4.3 km/h — a walk.
      final walk = sim.straight(meters: 300, paceSecondsPerKm: 833);
      final track = buildTrack(walk);
      expect(track.distanceMeters, closeTo(300, 20));
    });

    test('signal outage does not create phantom distance', () {
      final clean = sim.straight(meters: 2000);
      final gapped = withOutage(clean, 100, 400);
      final track = buildTrack(gapped);
      // The gap is a straight line, so distance stays close to 2 km.
      expect(track.distanceMeters, closeTo(2000, 60));
    });

    test('duplicate coordinates are rejected', () {
      final filter = GpsFilter();
      final p = sim.straight(meters: 100).first;
      filter.add(p);
      final dup = GpsPoint(
        lat: p.lat,
        lon: p.lon,
        timestamp: p.timestamp.add(const Duration(seconds: 1)),
        accuracy: 4,
      );
      expect(filter.add(dup).verdict, GpsVerdict.rejectedDuplicate);
    });
  });

  group('TrackBuilder pause', () {
    test('pause excludes time from moving but not elapsed', () {
      final builder = TrackBuilder();
      final start = DateTime(2026, 1, 1, 8);
      builder.start(start);

      final points = sim.straight(meters: 1000, paceSecondsPerKm: 300);
      const pauseAt = 100;
      const pauseLength = Duration(minutes: 5);

      for (var i = 0; i < pauseAt; i++) {
        builder.add(points[i]);
      }

      final pauseStart = points[pauseAt].timestamp;
      builder.pause(pauseStart);
      final resumeAt = pauseStart.add(pauseLength);
      builder.resume(resumeAt);

      // Remaining samples are shifted forward by the pause duration, exactly
      // as a real recorder would emit them.
      for (var i = pauseAt; i < points.length; i++) {
        final p = points[i];
        builder.add(
          GpsPoint(
            lat: p.lat,
            lon: p.lon,
            timestamp: p.timestamp.add(pauseLength),
            altitude: p.altitude,
            accuracy: p.accuracy,
            speed: p.speed,
          ),
        );
      }

      // Moving time should be ~300 s; elapsed includes the 5 min pause.
      expect(builder.moving.inSeconds, closeTo(300, 20));
      final elapsed = builder.points.last.elapsed;
      expect(elapsed.inSeconds, greaterThan(builder.moving.inSeconds + 250));
    });
  });

  group('TrackBuilder elevation', () {
    test('elevation gain ignores sub-threshold jitter', () {
      final builder = TrackBuilder();
      final start = DateTime(2026, 1, 1, 8);
      builder.start(start);
      final base = sim.straight(meters: 100);
      for (var i = 0; i < base.length; i++) {
        final p = base[i];
        builder.add(
          GpsPoint(
            lat: p.lat,
            lon: p.lon,
            timestamp: p.timestamp,
            // ±1 m jitter, below the 2 m threshold.
            altitude: 10 + (i.isEven ? 1.0 : -1.0),
            accuracy: 4,
          ),
        );
      }
      expect(builder.points.last.elevationGain, lessThan(3));
    });

    test('elevation gain accumulates real climbs', () {
      final builder = TrackBuilder();
      final start = DateTime(2026, 1, 1, 8);
      builder.start(start);
      final base = sim.straight(meters: 100);
      for (var i = 0; i < base.length; i++) {
        final p = base[i];
        builder.add(
          GpsPoint(
            lat: p.lat,
            lon: p.lon,
            timestamp: p.timestamp,
            altitude: 10 + i * 1.0,
            accuracy: 4,
          ),
        );
      }
      // 31 samples climbing 1 m each = 30 m of real gain. The low-pass filter
      // lags slightly, so we allow a small shortfall but require most of it.
      expect(builder.points.last.elevationGain, greaterThan(25));
      expect(builder.points.last.elevationGain, lessThan(31));
    });
  });
}
