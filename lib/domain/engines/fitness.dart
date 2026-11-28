import '../models/effort_sample.dart';
import 'daniels.dart';

/// Current fitness: the best VDOT among recent efforts, and what it says
/// about race times and training paces.
class FitnessEstimate {
  const FitnessEstimate({
    required this.vdot,
    required this.fromMeters,
    required this.fromTime,
    required this.fromDate,
    required this.fromActivityId,
    required this.predictions,
    required this.paces,
  });

  final double vdot;
  final double fromMeters;
  final Duration fromTime;
  final DateTime fromDate;
  final String fromActivityId;

  /// 5K, 10K, half and marathon, in that order.
  final Map<double, Duration> predictions;
  final TrainingPaces paces;
}

abstract final class Fitness {
  /// Efforts shorter than this say little about endurance.
  static const minMeters = 3000.0;

  /// Only efforts this recent count.
  static const window = Duration(days: 84);

  static const raceDistances = [5000.0, 10000.0, 21097.5, 42195.0];

  static EffortSample? _best(
    Iterable<EffortSample> efforts,
    DateTime from,
    DateTime to,
  ) {
    EffortSample? best;
    var bestVdot = 0.0;
    for (final e in efforts) {
      if (e.meters < minMeters) continue;
      if (e.date.isBefore(from) || e.date.isAfter(to)) continue;
      final v = Daniels.vdot(e.meters, e.time);
      if (v > bestVdot) {
        bestVdot = v;
        best = e;
      }
    }
    return best;
  }

  /// Null when there is no effort of 3 km or more in the last 12 weeks.
  static FitnessEstimate? estimate(
    List<EffortSample> efforts, {
    required DateTime now,
  }) {
    final best = _best(efforts, now.subtract(window), now);
    if (best == null) return null;
    final vdot = Daniels.vdot(best.meters, best.time);
    return FitnessEstimate(
      vdot: vdot,
      fromMeters: best.meters,
      fromTime: best.time,
      fromDate: best.date,
      fromActivityId: best.activityId,
      predictions: {for (final d in raceDistances) d: Daniels.predict(vdot, d)},
      paces: Daniels.paces(vdot),
    );
  }

  /// The fitness at the end of each of the last [months] months that had
  /// a qualifying effort in its 12-week window, oldest first.
  static List<(DateTime, double)> history(
    List<EffortSample> efforts, {
    required DateTime now,
    int months = 12,
  }) {
    final out = <(DateTime, double)>[];
    for (var i = months - 1; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      final monthEnd = DateTime(
        month.year,
        month.month + 1,
      ).subtract(const Duration(milliseconds: 1));
      final end = monthEnd.isAfter(now) ? now : monthEnd;
      final best = _best(efforts, end.subtract(window), end);
      if (best != null) out.add((month, Daniels.vdot(best.meters, best.time)));
    }
    return out;
  }
}
