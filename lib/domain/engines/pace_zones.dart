import '../models/gps_point.dart';

/// Six pace zones relative to threshold pace, and the time spent in each.
/// Zones are by speed as a share of threshold speed: under 78%, 78–88%,
/// 88–94%, 94–101%, 101–106%, and over 106%.
abstract final class PaceZones {
  static const _edges = [0.78, 0.88, 0.94, 1.01, 1.06];
  static const names = [
    'Recovery',
    'Endurance',
    'Tempo',
    'Threshold',
    'VO2 max',
    'Anaerobic',
  ];

  /// Pace is averaged over this much moving time before it's zoned.
  static const window = Duration(seconds: 30);

  /// Each zone as (fastest, slowest) seconds per km. Zone 1 has no slow
  /// end (infinity) and zone 6 no fast end (0).
  static List<(double, double)> bounds(double thresholdSecPerKm) {
    final t = thresholdSecPerKm;
    return [
      for (var z = 0; z < 6; z++)
        (
          z == 5 ? 0.0 : t / _edges[z],
          z == 0 ? double.infinity : t / _edges[z - 1],
        ),
    ];
  }

  static int _zone(double ratio) {
    for (var i = 0; i < _edges.length; i++) {
      if (ratio < _edges[i]) return i;
    }
    return 5;
  }

  /// Moving time in each of the six zones; the times add up to the
  /// track's moving time.
  static List<Duration> timeIn(
    List<TrackPoint> track,
    double thresholdSecPerKm,
  ) {
    final ms = List<int>.filled(6, 0);
    if (track.length < 2 || thresholdSecPerKm <= 0) {
      return [for (final m in ms) Duration(milliseconds: m)];
    }
    final thresholdSpeed = 1000 / thresholdSecPerKm; // m/s
    var windowMs = 0;
    var windowMeters = 0.0;
    void close() {
      if (windowMs <= 0) return;
      final speed = windowMeters / (windowMs / 1000);
      ms[_zone(speed / thresholdSpeed)] += windowMs;
      windowMs = 0;
      windowMeters = 0;
    }

    for (var i = 1; i < track.length; i++) {
      final dt = (track[i].moving - track[i - 1].moving).inMilliseconds;
      if (dt <= 0) continue; // paused
      windowMs += dt;
      windowMeters += track[i].cumulativeMeters - track[i - 1].cumulativeMeters;
      if (windowMs >= window.inMilliseconds) close();
    }
    close();
    return [for (final m in ms) Duration(milliseconds: m)];
  }
}
