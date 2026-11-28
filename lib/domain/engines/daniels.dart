import 'dart:math' as math;

/// Training paces in seconds per km.
class TrainingPaces {
  const TrainingPaces({
    required this.easy,
    required this.marathon,
    required this.threshold,
    required this.interval,
    required this.repetition,
  });

  /// Faster and slower ends of easy running.
  final (double, double) easy;
  final double marathon;
  final double threshold;
  final double interval;
  final double repetition;
}

/// Jack Daniels' running formula (with Gilbert): a fitness score (VDOT)
/// from a race, the race time a VDOT predicts, and training paces.
abstract final class Daniels {
  /// Oxygen cost of running at [v] metres per minute.
  static double _vo2(double v) => -4.60 + 0.182258 * v + 0.000104 * v * v;

  /// The fraction of VO2max that can be held for [minutes].
  static double _fraction(double minutes) =>
      0.8 +
      0.1894393 * math.exp(-0.012778 * minutes) +
      0.2989558 * math.exp(-0.1932605 * minutes);

  /// VDOT for covering [meters] in [time]; 0 for impossible input.
  static double vdot(double meters, Duration time) {
    final minutes = time.inMilliseconds / 60000;
    if (meters <= 0 || minutes <= 0) return 0;
    final v = _vo2(meters / minutes) / _fraction(minutes);
    return v.isFinite && v > 0 ? v : 0;
  }

  /// The time a runner with [vdot] would race [meters] in.
  static Duration predict(double vdot, double meters) {
    // VDOT falls as time grows for a fixed distance: bisect on minutes.
    var lo = 0.5, hi = 3000.0;
    for (var i = 0; i < 80; i++) {
      final mid = (lo + hi) / 2;
      if (Daniels.vdot(meters, Duration(milliseconds: (mid * 60000).round())) >
          vdot) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return Duration(milliseconds: ((lo + hi) / 2 * 60000).round());
  }

  /// Seconds per km when running at [fraction] of [vdot].
  static double paceAt(double vdot, double fraction) {
    const a = 0.000104, b = 0.182258;
    final o2 = vdot * fraction + 4.60;
    final v = (-b + math.sqrt(b * b + 4 * a * o2)) / (2 * a); // m/min
    return 60000 / v;
  }

  static TrainingPaces paces(double vdot) => TrainingPaces(
    easy: (paceAt(vdot, 0.70), paceAt(vdot, 0.62)),
    marathon: predict(vdot, 42195).inMilliseconds / 1000 / 42.195,
    threshold: paceAt(vdot, 0.88),
    interval: paceAt(vdot, 0.975),
    repetition: paceAt(vdot, 1.05),
  );

  /// Peter Riegel's endurance formula: T2 = T1 · (D2/D1)^1.06.
  static Duration riegel(
    double fromMeters,
    Duration fromTime,
    double toMeters,
  ) => Duration(
    milliseconds:
        (fromTime.inMilliseconds * math.pow(toMeters / fromMeters, 1.06))
            .round(),
  );
}
