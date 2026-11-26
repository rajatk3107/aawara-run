import '../models/activity.dart';
import '../models/gps_point.dart';
import 'track_builder.dart';

/// Computes fixed-distance splits (every 1 km and every 1 mile).
///
/// Splits are *fixed* boundaries measured from the activity start. They are
/// deliberately independent of rolling-distance PRs and of loop boundaries.
class SplitsEngine {
  const SplitsEngine();

  /// Builds splits for [unitMeters] (1000 for km, 1609.344 for miles).
  List<RunSplit> compute(
    TrackBuilder track, {
    required double unitMeters,
    required String unitLabel,
  }) {
    final points = track.points;
    if (points.length < 2) return const [];

    final total = track.distanceMeters;
    if (total < 1) return const [];

    final splits = <RunSplit>[];
    var index = 1;
    var startMeters = 0.0;

    while (startMeters < total) {
      final endMeters = (startMeters + unitMeters).clamp(0.0, total);
      final isPartial = endMeters - startMeters < unitMeters - 0.5;

      final startCross = track.crossingAt(startMeters);
      final endCross = track.crossingAt(endMeters);
      if (startCross == null || endCross == null) break;

      final duration = endCross.moving - startCross.moving;
      final elevation = _elevationBetween(points, startMeters, endMeters);
      final quality = _qualityBetween(points, startMeters, endMeters);

      splits.add(
        RunSplit(
          index: index,
          unit: unitLabel,
          startMeters: startMeters,
          endMeters: endMeters,
          startTime: startCross.timestamp,
          endTime: endCross.timestamp,
          duration: duration,
          elevationGain: elevation,
          quality: quality,
          isPartial: isPartial,
        ),
      );

      startMeters = endMeters;
      index++;
      if (isPartial) break;
    }

    return splits;
  }

  double _elevationBetween(
    List<TrackPoint> points,
    double from,
    double to,
  ) {
    double gain = 0;
    double? anchor;
    for (final p in points) {
      if (p.cumulativeMeters < from) continue;
      if (p.cumulativeMeters > to) break;
      final alt = p.point.altitude;
      if (alt == null) continue;
      if (anchor == null) {
        anchor = alt;
        continue;
      }
      final diff = alt - anchor;
      if (diff.abs() >= 2.0) {
        if (diff > 0) gain += diff;
        anchor = alt;
      }
    }
    return gain;
  }

  GpsQuality _qualityBetween(
    List<TrackPoint> points,
    double from,
    double to,
  ) {
    final accuracies = <double>[];
    for (final p in points) {
      if (p.cumulativeMeters < from) continue;
      if (p.cumulativeMeters > to) break;
      final a = p.accuracy;
      if (a != null && a > 0) accuracies.add(a);
    }
    if (accuracies.isEmpty) return GpsQuality.fair;
    final avg = accuracies.reduce((a, b) => a + b) / accuracies.length;
    if (avg <= 8) return GpsQuality.good;
    if (avg <= 18) return GpsQuality.fair;
    return GpsQuality.poor;
  }

  /// Index of the fastest complete split, or null.
  int? fastestIndex(List<RunSplit> splits) {
    final complete = splits.where((s) => !s.isPartial).toList();
    if (complete.isEmpty) return null;
    complete.sort((a, b) => a.paceSecondsPerKm.compareTo(b.paceSecondsPerKm));
    return complete.first.index;
  }

  int? slowestIndex(List<RunSplit> splits) {
    final complete = splits.where((s) => !s.isPartial).toList();
    if (complete.isEmpty) return null;
    complete.sort((a, b) => b.paceSecondsPerKm.compareTo(a.paceSecondsPerKm));
    return complete.first.index;
  }
}
