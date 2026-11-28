import 'dart:math' as math;

import '../models/gps_point.dart';

/// Grade-adjusted pace: what a hilly run is worth on the flat, from
/// Minetti's energy cost of running on a slope.
abstract final class GradeAdjust {
  /// Altitude is averaged over this many metres either side of a point.
  static const smoothMeters = 25.0;
  static const maxGrade = 0.30;
  static const _flatCost = 3.6;

  /// Energy cost (J/kg/m) of running at [grade] (rise over run).
  static double cost(double grade) {
    final i = grade.clamp(-maxGrade, maxGrade);
    return 155.4 * math.pow(i, 5) -
        30.4 * math.pow(i, 4) -
        43.3 * math.pow(i, 3) +
        46.3 * i * i +
        19.5 * i +
        _flatCost;
  }

  /// Seconds per km on the flat for the same effort, or null when fewer
  /// than 80% of points have an altitude.
  static double? gapSecondsPerKm(List<TrackPoint> track) {
    if (track.length < 2) return null;
    final pts = [
      for (final p in track)
        if (p.point.altitude != null) p,
    ];
    if (pts.length < 2 || pts.length < track.length * 0.8) return null;

    // Moving average of altitude over ±25 m of distance (two pointers).
    final smooth = List<double>.filled(pts.length, 0);
    var lo = 0, hi = 0;
    var sum = 0.0;
    for (var i = 0; i < pts.length; i++) {
      final at = pts[i].cumulativeMeters;
      while (hi < pts.length && pts[hi].cumulativeMeters <= at + smoothMeters) {
        sum += pts[hi].point.altitude!;
        hi++;
      }
      while (pts[lo].cumulativeMeters < at - smoothMeters) {
        sum -= pts[lo].point.altitude!;
        lo++;
      }
      smooth[i] = sum / (hi - lo);
    }

    var flat = 0.0, covered = 0.0;
    for (var i = 1; i < pts.length; i++) {
      final d = pts[i].cumulativeMeters - pts[i - 1].cumulativeMeters;
      if (d <= 0) continue;
      final grade = (smooth[i] - smooth[i - 1]) / d;
      flat += d * cost(grade) / _flatCost;
      covered += d;
    }
    final total = track.last.cumulativeMeters - track.first.cumulativeMeters;
    final seconds =
        (track.last.moving - track.first.moving).inMilliseconds / 1000;
    if (covered <= 0 || flat <= 0 || seconds <= 0 || total <= 0) return null;
    // Stretches between points without altitude count as flat.
    final flatTotal = flat + (total - covered);
    return seconds / (flatTotal / 1000);
  }
}
