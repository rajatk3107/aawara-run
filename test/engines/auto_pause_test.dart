import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/auto_pause.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

void main() {
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  /// [count] fixes at one position (optionally jittered), 1 s apart.
  List<GpsPoint> stand(GpsPoint at, int count,
      {double jitter = 0, double accuracy = 5}) {
    return [
      for (var i = 1; i <= count; i++)
        () {
          // Deterministic ±jitter metres, alternating direction.
          final dn = jitter == 0 ? 0.0 : (i.isEven ? jitter : -jitter);
          final de = jitter == 0 ? 0.0 : (i % 3 == 0 ? jitter : -jitter);
          final (lat, lon) = Geo.offset(at.lat, at.lon, dn, de);
          return GpsPoint(
            lat: lat,
            lon: lon,
            timestamp: at.timestamp.add(Duration(seconds: i)),
            accuracy: accuracy,
          );
        }(),
    ];
  }

  List<AutoPauseChange> feed(AutoPauseDetector d, List<GpsPoint> pts) =>
      [for (final p in pts) d.add(p)];

  test('steady running never pauses', () {
    final d = AutoPauseDetector(AutoPauseConfig.run);
    final changes = feed(d, sim.straight(meters: 1000));
    expect(changes, isNot(contains(AutoPauseChange.paused)));
    expect(d.isPaused, isFalse);
  });

  test('standing still for 3 s pauses exactly once', () {
    final d = AutoPauseDetector(AutoPauseConfig.run);
    final run = sim.straight(meters: 200);
    final changes = [...feed(d, run), ...feed(d, stand(run.last, 10))];
    expect(changes.where((c) => c == AutoPauseChange.paused).length, 1);
    expect(d.isPaused, isTrue);
  });

  test('GPS drift under 5 m while stopped does not resume', () {
    final d = AutoPauseDetector(AutoPauseConfig.run);
    final run = sim.straight(meters: 200);
    feed(d, run);
    feed(d, stand(run.last, 8));
    expect(d.isPaused, isTrue);
    final drift = stand(run.last.copyWithTime(run.last.timestamp
            .add(const Duration(seconds: 8))), 30, jitter: 3);
    final changes = feed(d, drift);
    expect(changes, isNot(contains(AutoPauseChange.resumed)));
    expect(d.isPaused, isTrue);
  });

  test('moving on from the stop point resumes once', () {
    final d = AutoPauseDetector(AutoPauseConfig.run);
    final run = sim.straight(meters: 200);
    feed(d, run);
    final stop = stand(run.last, 8);
    feed(d, stop);
    final onward = SimRoute(startLat: run.last.lat, startLon: run.last.lon)
        .straight(meters: 50, startAt: stop.last.timestamp);
    final changes = feed(d, onward);
    expect(changes.where((c) => c == AutoPauseChange.resumed).length, 1);
    expect(d.isPaused, isFalse);
  });

  test('fixes worse than 25 m accuracy are ignored', () {
    final d = AutoPauseDetector(AutoPauseConfig.run);
    final run = sim.straight(meters: 200);
    feed(d, run);
    feed(d, stand(run.last, 8));
    expect(d.isPaused, isTrue);
    final wild = stand(run.last, 10, jitter: 30, accuracy: 60);
    final changes = feed(d, wild);
    expect(changes, everyElement(AutoPauseChange.none));
    expect(d.isPaused, isTrue);
  });

  test('a 0.8 m/s crawl pauses a ride but not a run', () {
    // 0.8 m/s = 1250 s/km.
    final crawl = sim.straight(meters: 60, paceSecondsPerKm: 1250);
    final ride = AutoPauseDetector(AutoPauseConfig.ride);
    final run = AutoPauseDetector(AutoPauseConfig.run);
    expect(feed(ride, crawl), contains(AutoPauseChange.paused));
    expect(feed(run, crawl), isNot(contains(AutoPauseChange.paused)));
  });

  test('reset clears the paused state', () {
    final d = AutoPauseDetector(AutoPauseConfig.run);
    final run = sim.straight(meters: 200);
    feed(d, run);
    feed(d, stand(run.last, 8));
    d.reset();
    expect(d.isPaused, isFalse);
  });
}

extension on GpsPoint {
  GpsPoint copyWithTime(DateTime t) =>
      GpsPoint(lat: lat, lon: lon, timestamp: t, accuracy: accuracy);
}
