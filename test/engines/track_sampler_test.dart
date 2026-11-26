import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/track_sampler.dart';
import 'package:aawara_run/domain/models/activity_track.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

void main() {
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  group('downsampleTrack', () {
    // 1 m/s sampled at 1 Hz → one point per metre.
    final km = sim.straight(meters: 1000, paceSecondsPerKm: 1000);

    test('1 km at 1 m spacing keeps ~67 points incl. first and last', () {
      final out = downsampleTrack(km);
      expect(out.length, inInclusiveRange(60, 75));
      expect(out.first, same(km.first));
      expect(out.last, same(km.last));
    });

    test('empty in, empty out; one point in, one point out', () {
      expect(downsampleTrack(const []), isEmpty);
      expect(downsampleTrack([km.first]), [km.first]);
    });

    test('kept points (except the last) are at least the spacing apart', () {
      final out = downsampleTrack(km, minSpacingMeters: 25);
      for (var i = 1; i < out.length - 1; i++) {
        final d = Geo.distance(
            out[i - 1].lat, out[i - 1].lon, out[i].lat, out[i].lon);
        expect(d, greaterThanOrEqualTo(25 - 1e-6));
      }
    });
  });

  group('nearestTrackId', () {
    ActivityTrack track(String id, List<GpsPoint> pts) => ActivityTrack(
          activityId: id,
          name: id,
          sport: SportType.run,
          startedAt: DateTime(2026),
          points: pts,
        );

    // Track A heads north from the start; track B starts 2 km east.
    // Geo.offset takes (lat, lon, metresNorth, metresEast).
    final a = track('a', sim.straight(meters: 500));
    final eastStart = Geo.offset(sim.startLat, sim.startLon, 0, 2000);
    final b = track(
      'b',
      SimRoute(startLat: eastStart.$1, startLon: eastStart.$2)
          .straight(meters: 500),
    );

    test('returns the track within 30 m of the tap', () {
      // 10 m east of the midpoint of track A.
      final mid = Geo.offset(sim.startLat, sim.startLon, 250, 0);
      final tap = Geo.offset(mid.$1, mid.$2, 0, 10);
      expect(nearestTrackId([a, b], tap.$1, tap.$2), 'a');
    });

    test('returns null when every track is further than 30 m away', () {
      final far = Geo.offset(sim.startLat, sim.startLon, 0, 1000);
      expect(nearestTrackId([a, b], far.$1, far.$2), isNull);
    });

    test('ignores tracks with fewer than two points', () {
      final lone = track('lone', [sim.straight(meters: 10).first]);
      expect(nearestTrackId([lone], sim.startLat, sim.startLon), isNull);
    });
  });
}
