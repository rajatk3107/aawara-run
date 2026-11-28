import 'dart:math' as math;

import '../models/activity.dart';
import '../models/distances.dart';
import 'track_builder.dart';

/// A single rolling-distance effort found inside a track.
class Effort {
  const Effort({
    required this.distanceMeters,
    required this.startMeters,
    required this.endMeters,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.startLat,
    required this.startLon,
    required this.endLat,
    required this.endLon,
    required this.quality,
  });

  final double distanceMeters;
  final double startMeters;
  final double endMeters;
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;
  final double startLat;
  final double startLon;
  final double endLat;
  final double endLon;
  final GpsQuality quality;

  double get paceSecondsPerKm {
    if (duration.inMilliseconds <= 0) return 0;
    return (duration.inMilliseconds / 1000.0) / (distanceMeters / 1000.0);
  }

  int get seconds => duration.inSeconds;
}

/// Rolling-distance personal record engine.
///
/// ## Why rolling windows
///
/// A "fastest 1 km" is not the first kilometre of a run, nor any
/// kilometre-aligned segment. It is the fastest contiguous 1 km anywhere in
/// the activity. The same applies to every configured distance.
///
/// ## Algorithm
///
/// For a target distance `D` over a track with cumulative distances
/// `c[0..n-1]` and moving times `m[0..n-1]`:
///
/// 1. Two-pointer sweep. For each start index `i`, advance `j` until
///    `c[j] - c[i] >= D`. Because `c` is monotonically non-decreasing, `j`
///    never moves backwards, giving **O(n)** per distance instead of O(n²).
/// 2. Exact boundaries. The window rarely lands on a sample, so the true
///    start is `c[i]` and the true end is `c[i] + D`. The end time is
///    interpolated between `j-1` and `j`:
///    `t = m[j-1] + (m[j] - m[j-1]) * (c[i] + D - c[j-1]) / (c[j] - c[j-1])`.
/// 3. Minimum. Track the smallest `t - m[i]` across all `i`.
///
/// This is exact for the sampled track and runs in linear time, so it can be
/// re-evaluated on every GPS update without stalling the UI.
///
/// ## GPS-quality safeguards
///
/// A false PR is worse than a missed one, so a candidate effort is rejected
/// when:
///  * its implied pace is faster than [minPaceSecondsPerKm] (physiologically
///    implausible, i.e. GPS drift),
///  * the window contains fewer than [minSamplesPerEffort] samples,
///  * the window's mean horizontal accuracy is worse than
///    [maxMeanAccuracyMeters].
class PrEngine {
  PrEngine({
    this.minPaceSecondsPerKm = 150.0,
    this.minSamplesPerEffort = 4,
    this.maxMeanAccuracyMeters = 35.0,
  });

  /// 2:30/km — faster than this is treated as GPS error, not running.
  final double minPaceSecondsPerKm;
  final int minSamplesPerEffort;
  final double maxMeanAccuracyMeters;

  /// Finds the fastest effort of exactly [distanceMeters] in [track].
  Effort? fastestEffort(TrackBuilder track, double distanceMeters) {
    final points = track.points;
    if (points.length < 2) return null;
    if (track.distanceMeters < distanceMeters) return null;

    final n = points.length;
    var bestSeconds = double.infinity;
    Effort? best;

    // Running totals of reported accuracy, so a window's mean is O(1)
    // instead of re-summing the whole window for every start point.
    final accSum = List<double>.filled(n + 1, 0);
    final accCount = List<int>.filled(n + 1, 0);
    for (var k = 0; k < n; k++) {
      final a = points[k].accuracy;
      final has = a != null && a > 0;
      accSum[k + 1] = accSum[k] + (has ? a : 0);
      accCount[k + 1] = accCount[k] + (has ? 1 : 0);
    }

    var j = 1;
    for (var i = 0; i < n - 1; i++) {
      final startMeters = points[i].cumulativeMeters;
      final targetEnd = startMeters + distanceMeters;
      if (targetEnd > track.distanceMeters) break;

      if (j <= i) j = i + 1;
      while (j < n && points[j].cumulativeMeters < targetEnd) {
        j++;
      }
      if (j >= n) break;

      final before = points[j - 1];
      final after = points[j];
      final span = after.cumulativeMeters - before.cumulativeMeters;
      final t = span <= 0
          ? 0.0
          : ((targetEnd - before.cumulativeMeters) / span).clamp(0.0, 1.0);

      final endMovingMs =
          before.moving.inMilliseconds +
          ((after.moving.inMilliseconds - before.moving.inMilliseconds) * t)
              .round();

      final durationMs = endMovingMs - points[i].moving.inMilliseconds;
      if (durationMs <= 0) continue;

      final seconds = durationMs / 1000.0;
      final pace = seconds / (distanceMeters / 1000.0);
      if (pace < minPaceSecondsPerKm) continue;

      final sampleCount = j - i + 1;
      if (sampleCount < minSamplesPerEffort) continue;

      final count = accCount[j + 1] - accCount[i];
      final meanAccuracy = count == 0
          ? 0.0
          : (accSum[j + 1] - accSum[i]) / count;
      if (meanAccuracy > maxMeanAccuracyMeters) continue;

      if (seconds < bestSeconds) {
        bestSeconds = seconds;
        final (endLat, endLon) = _interpolate(
          before.lat,
          before.lon,
          after.lat,
          after.lon,
          t,
        );
        best = Effort(
          distanceMeters: distanceMeters,
          startMeters: startMeters,
          endMeters: targetEnd,
          startTime: points[i].timestamp,
          endTime: DateTime.fromMillisecondsSinceEpoch(
            points[i].timestamp.millisecondsSinceEpoch + durationMs,
          ),
          duration: Duration(milliseconds: durationMs),
          startLat: points[i].lat,
          startLon: points[i].lon,
          endLat: endLat,
          endLon: endLon,
          quality: _quality(meanAccuracy),
        );
      }
    }

    return best;
  }

  /// Fastest effort for every configured distance.
  Map<double, Effort> allEfforts(
    TrackBuilder track, {
    List<PrDistance> distances = Distances.defaultPrDistances,
  }) {
    final out = <double, Effort>{};
    for (final d in distances) {
      final effort = fastestEffort(track, d.meters);
      if (effort != null) out[d.meters] = effort;
    }
    return out;
  }

  /// Live comparison of the *current* rolling effort against stored PRs.
  ///
  /// The current effort for distance `D` is the trailing `D` metres ending at
  /// the latest sample. Its elapsed time is compared against the PR time.
  List<LivePrComparison> liveComparisons(
    TrackBuilder track,
    Map<int, int> prSecondsByMeters, {
    List<PrDistance> distances = Distances.defaultPrDistances,
  }) {
    final total = track.distanceMeters;
    if (total < 50) return const [];

    final out = <LivePrComparison>[];
    for (final d in distances) {
      final pr = prSecondsByMeters[d.meters.round()];
      if (pr == null) continue;

      final startMeters = total - d.meters;
      if (startMeters < 0) {
        // Effort in progress: compare partial progress against PR pace.
        final elapsed = track.moving.inSeconds;
        if (elapsed <= 0) continue;
        final projected = (elapsed / (total / d.meters)).round();
        out.add(
          LivePrComparison(
            distanceMeters: d.meters,
            label: d.label,
            currentSeconds: elapsed,
            prSeconds: pr,
            deltaSeconds: projected - pr,
            progress: (total / d.meters).clamp(0.0, 1.0),
          ),
        );
        continue;
      }

      final start = track.crossingAt(startMeters);
      if (start == null) continue;
      final currentSeconds =
          track.moving.inMilliseconds - start.moving.inMilliseconds;
      if (currentSeconds <= 0) continue;

      out.add(
        LivePrComparison(
          distanceMeters: d.meters,
          label: d.label,
          currentSeconds: (currentSeconds / 1000).round(),
          prSeconds: pr,
          deltaSeconds: (currentSeconds / 1000).round() - pr,
          progress: 1.0,
        ),
      );
    }
    return out;
  }

  GpsQuality _quality(double meanAccuracy) {
    if (meanAccuracy <= 8) return GpsQuality.good;
    if (meanAccuracy <= 18) return GpsQuality.fair;
    return GpsQuality.poor;
  }

  (double, double) _interpolate(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
    double t,
  ) {
    return (lat1 + (lat2 - lat1) * t, lon1 + (lon2 - lon1) * t);
  }

  /// Best time per distance across a set of completed activities.
  ///
  /// Used to seed the PR dashboard from history.
  Map<int, int> bestTimesFrom(List<Map<int, int>> perActivity) {
    final best = <int, int>{};
    for (final activity in perActivity) {
      activity.forEach((meters, seconds) {
        final existing = best[meters];
        if (existing == null || seconds < existing) {
          best[meters] = seconds;
        }
      });
    }
    return best;
  }

  /// Pace consistency score (0..1) — 1 means perfectly even pacing.
  double consistency(List<RunSplit> splits) {
    final paces = splits
        .where((s) => !s.isPartial && s.paceSecondsPerKm > 0)
        .map((s) => s.paceSecondsPerKm)
        .toList();
    if (paces.length < 2) return 1.0;
    final mean = paces.reduce((a, b) => a + b) / paces.length;
    if (mean <= 0) return 0;
    final variance =
        paces.map((p) => math.pow(p - mean, 2)).reduce((a, b) => a + b) /
        paces.length;
    final cv = math.sqrt(variance) / mean;
    return (1 - cv).clamp(0.0, 1.0);
  }
}
