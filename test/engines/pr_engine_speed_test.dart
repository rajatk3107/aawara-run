import 'package:aawara_run/domain/engines/pr_engine.dart';
import 'package:aawara_run/domain/engines/track_builder.dart';
import 'package:aawara_run/domain/models/activity.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

void main() {
  test('best efforts on a long run stay fast (no full window re-scan)', () {
    // A 35 km run sampled every second, like an imported watch file.
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    final pts = sim.straight(meters: 35000, paceSecondsPerKm: 360);
    final track = TrackBuilder();
    for (final p in pts) {
      track.add(p);
    }
    final engine = PrEngine();
    // Warm up the VM, then time it.
    engine.allEfforts(track);
    final watch = Stopwatch()..start();
    final efforts = engine.allEfforts(track);
    watch.stop();
    expect(efforts, isNotEmpty);
    expect(
      watch.elapsedMilliseconds,
      lessThan(300),
      reason: 'took ${watch.elapsedMilliseconds} ms',
    );
  });

  test('accuracy is averaged over exactly the effort window', () {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    // 1 km in 300 s: the only 1 km window is the whole run. The first
    // 100 samples are at 30 m and the rest at 4 m, so the mean is
    // (100·30 + 201·4) / 301 ≈ 12.6 m → fair; counted wrong (one sample
    // short or long at either end) it still is, so also check a mean
    // that sits right on the 18 m line.
    List<GpsPoint> with_(int poor) => [
      for (final (i, p) in sim.straight(meters: 1000).indexed)
        GpsPoint(
          lat: p.lat,
          lon: p.lon,
          timestamp: p.timestamp,
          accuracy: i < poor ? 30 : 4,
          speed: p.speed,
        ),
    ];
    GpsQuality quality(int poor) {
      final track = TrackBuilder();
      for (final p in with_(poor)) {
        track.add(p);
      }
      return PrEngine().fastestEffort(track, 1000)!.quality;
    }

    expect(quality(0), GpsQuality.good);
    expect(quality(100), GpsQuality.fair);
    // 301 samples: 30·k + 4·(301−k) ≤ 18·301 ⇔ k ≤ 162.
    expect(quality(162), GpsQuality.fair);
    expect(quality(163), GpsQuality.poor);
  });
}
