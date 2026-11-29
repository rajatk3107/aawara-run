import 'dart:math' as math;

/// Formatting helpers for running metrics.
///
/// Pace is stored internally as **seconds per kilometre** regardless of the
/// display unit, so switching units never mutates stored data.
class Fmt {
  const Fmt._();

  static const double metersPerMile = 1609.344;

  /// `32:45` or `1:02:45` for durations.
  static String duration(Duration d) {
    final total = d.inSeconds;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  /// `1h 44m`, `32m 10s`, `45s` — compact duration for feed cards.
  static String durationShort(Duration d) {
    final total = d.inSeconds;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }

  /// `Today at 7:11 AM`, `Yesterday at 7:21 AM`, `November 27 at 7:39 AM`,
  /// with the year added when it isn't the current one.
  static String feedDate(DateTime d, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final day = DateTime(d.year, d.month, d.day);
    final diff = DateTime(
      today.year,
      today.month,
      today.day,
    ).difference(day).inDays;
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final when = switch (diff) {
      0 => 'Today',
      1 => 'Yesterday',
      _ =>
        d.year == today.year
            ? '${months[d.month - 1]} ${d.day}'
            : '${months[d.month - 1]} ${d.day}, ${d.year}',
    };
    return '$when at ${timeOfDay(d)}';
  }

  /// `3,582` — whole number with thousands separators.
  static String thousands(num v) {
    final digits = v.floor().abs().toString();
    final out = StringBuffer(v < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
      out.write(digits[i]);
    }
    return out.toString();
  }

  /// `5:08` — pace in seconds/km rendered for the given unit.
  static String pace(double secondsPerKm, {bool useMiles = false}) {
    if (secondsPerKm <= 0 || !secondsPerKm.isFinite) return '--:--';
    final perUnit = useMiles
        ? secondsPerKm * (metersPerMile / 1000.0)
        : secondsPerKm;
    if (perUnit > 59 * 60) return '--:--';
    final total = perUnit.round();
    final m = total ~/ 60;
    final s = total % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  /// `6.42` — distance in the active unit.
  static String distance(
    double meters, {
    bool useMiles = false,
    int decimals = 2,
  }) {
    final value = useMiles ? meters / metersPerMile : meters / 1000.0;
    return value.toStringAsFixed(decimals);
  }

  static String unitLabel({bool useMiles = false}) => useMiles ? 'MI' : 'KM';

  static String unitLabelLower({bool useMiles = false}) =>
      useMiles ? 'mi' : 'km';

  /// `+7s` / `-12s` style deltas.
  static String signedSeconds(int seconds) {
    final sign = seconds > 0 ? '+' : (seconds < 0 ? '-' : '');
    final abs = seconds.abs();
    if (abs >= 60) {
      final m = abs ~/ 60;
      final s = abs % 60;
      return '$sign$m:${s.toString().padLeft(2, '0')}';
    }
    return '$sign${abs}s';
  }

  /// `742` — calories estimate from distance and moving time.
  static int calories(double meters, Duration moving, {double weightKg = 70}) {
    final km = meters / 1000.0;
    final hours = moving.inSeconds / 3600.0;
    if (km <= 0 || hours <= 0) return 0;
    // MET-based approximation for running at the observed speed.
    final speedKmh = km / hours;
    final met = speedKmh < 8
        ? 8.3
        : speedKmh < 10
        ? 9.8
        : speedKmh < 12
        ? 11.0
        : speedKmh < 14
        ? 11.8
        : 12.8;
    return (met * weightKg * hours).round();
  }

  /// `Wed, Oct 24` style date.
  /// [shortDate], with the year added when it isn't the current one
  /// ("Sat, Jun 8, 2019").
  static String dateWithYear(DateTime d, {DateTime? now}) {
    final year = (now ?? DateTime.now()).year;
    return d.year == year ? shortDate(d) : '${shortDate(d)}, ${d.year}';
  }

  static String shortDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }

  static String weekdayLong(DateTime d) {
    const days = [
      'MONDAY',
      'TUESDAY',
      'WEDNESDAY',
      'THURSDAY',
      'FRIDAY',
      'SATURDAY',
      'SUNDAY',
    ];
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }

  static String timeOfDay(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final suffix = d.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $suffix';
  }

  /// Rounds a pace to the nearest 5 seconds for stable live display.
  static double smoothPace(double secondsPerKm) {
    if (secondsPerKm <= 0 || !secondsPerKm.isFinite) return 0;
    return (secondsPerKm / 5).round() * 5.0;
  }

  static double clampPace(double secondsPerKm) {
    if (!secondsPerKm.isFinite) return 0;
    return secondsPerKm.clamp(120.0, 1800.0);
  }

  static String elevation(double meters) => '${meters.round()}';

  static String percent(double v) => '${(v * 100).round()}%';

  static double median(List<double> values) {
    if (values.isEmpty) return 0;
    final sorted = [...values]..sort();
    final mid = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[mid]
        : (sorted[mid - 1] + sorted[mid]) / 2;
  }

  static double mean(List<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  static double stdDev(List<double> values) {
    if (values.length < 2) return 0;
    final m = mean(values);
    final variance =
        values.map((v) => math.pow(v - m, 2)).reduce((a, b) => a + b) /
        values.length;
    return math.sqrt(variance);
  }
}
