import 'dart:math' as math;

import '../models/gps_point.dart';

/// Beats per minute from a Bluetooth Heart Rate Measurement (0x2A37)
/// value: flags, then an 8- or 16-bit rate. Null when there's no reading.
int? parseHeartRateMeasurement(List<int> bytes) {
  if (bytes.isEmpty) return null;
  final wide = bytes[0] & 0x01 != 0;
  if (wide && bytes.length < 3) return null;
  if (!wide && bytes.length < 2) return null;
  final bpm = wide ? bytes[1] | bytes[2] << 8 : bytes[1];
  return bpm > 0 ? bpm : null;
}

/// Five heart-rate zones as shares of max heart rate.
abstract final class HeartZones {
  static const _edges = [0.5, 0.6, 0.7, 0.8, 0.9, 1.0];
  static const names = ['Easy', 'Moderate', 'Tempo', 'Threshold', 'Max'];

  /// (low, high) bpm for each zone.
  static List<(int, int)> bounds(int max) => [
    for (var z = 0; z < 5; z++)
      ((max * _edges[z]).round(), (max * _edges[z + 1]).round()),
  ];

  static int? _zone(int bpm, int max) {
    final p = bpm / max;
    if (p < _edges[0]) return null;
    for (var z = 1; z < 5; z++) {
      if (p < _edges[z]) return z - 1;
    }
    return 4;
  }

  /// Moving time in each zone. [hr] lines up with [track]; each interval
  /// uses the rate at its start, and gaps (null) aren't counted.
  static List<Duration> timeIn(List<TrackPoint> track, List<int?> hr, int max) {
    final ms = List<int>.filled(5, 0);
    for (var i = 1; i < track.length && i <= hr.length; i++) {
      final bpm = hr[i - 1];
      if (bpm == null) continue;
      final dt = (track[i].moving - track[i - 1].moving).inMilliseconds;
      if (dt <= 0) continue;
      final z = _zone(bpm, max);
      if (z != null) ms[z] += dt;
    }
    return [for (final m in ms) Duration(milliseconds: m)];
  }
}

/// Banister's training impulse: how hard a session was, from heart rate
/// reserve over moving time.
double trimp(
  List<TrackPoint> track,
  List<int?> hr, {
  required int max,
  required int rest,
}) {
  if (max <= rest) return 0;
  var total = 0.0;
  for (var i = 1; i < track.length && i <= hr.length; i++) {
    final bpm = hr[i - 1];
    if (bpm == null) continue;
    final dt = (track[i].moving - track[i - 1].moving).inMilliseconds;
    if (dt <= 0) continue;
    final r = ((bpm - rest) / (max - rest)).clamp(0.0, 1.0);
    total += dt / 60000 * r * 0.64 * math.exp(1.92 * r);
  }
  return total;
}

abstract final class HeartStats {
  /// (average, max) of the readings, or null when there are none.
  static (int, int)? of(List<int?> hr) {
    var sum = 0, n = 0, top = 0;
    for (final b in hr) {
      if (b == null) continue;
      sum += b;
      n++;
      if (b > top) top = b;
    }
    return n == 0 ? null : ((sum / n).round(), top);
  }
}

/// For each point time, the bpm of the nearest sample within [within]
/// (ties go to the later sample), or null.
List<int?> alignHeartRate(
  List<DateTime> points,
  List<(DateTime, int)> samples, {
  Duration within = const Duration(seconds: 10),
}) {
  if (samples.isEmpty) return List.filled(points.length, null);
  final sorted = [...samples]..sort((a, b) => a.$1.compareTo(b.$1));
  final out = <int?>[];
  var j = 0;
  for (final t in points) {
    while (j + 1 < sorted.length && !sorted[j + 1].$1.isAfter(t)) {
      j++;
    }
    (DateTime, int)? best;
    var bestGap = within + const Duration(microseconds: 1);
    for (final k in [j, j + 1]) {
      if (k < 0 || k >= sorted.length) continue;
      final gap = sorted[k].$1.difference(t).abs();
      if (gap <= within && gap <= bestGap) {
        best = sorted[k];
        bestGap = gap;
      }
    }
    out.add(best?.$2);
  }
  return out;
}
