import '../../core/utils/geo.dart';
import '../models/gps_point.dart';

/// Thresholds for automatic pausing.
class AutoPauseConfig {
  const AutoPauseConfig({
    required this.stopSpeedMps,
    required this.stopAfter,
    required this.resumeDistanceMeters,
    required this.maxAccuracyMeters,
  });

  /// Average speed over [stopAfter] below which you count as stopped.
  final double stopSpeedMps;
  final Duration stopAfter;

  /// Distance from the stop point that counts as moving again. Larger than
  /// typical GPS drift so standing still never resumes by itself.
  final double resumeDistanceMeters;

  /// Fixes less accurate than this are ignored entirely.
  final double maxAccuracyMeters;

  static const run = AutoPauseConfig(
    stopSpeedMps: 0.5,
    stopAfter: Duration(seconds: 3),
    resumeDistanceMeters: 6,
    maxAccuracyMeters: 25,
  );

  static const ride = AutoPauseConfig(
    stopSpeedMps: 1.0,
    stopAfter: Duration(seconds: 3),
    resumeDistanceMeters: 10,
    maxAccuracyMeters: 25,
  );
}

enum AutoPauseChange { none, paused, resumed }

/// Detects stops and restarts from position alone.
///
/// The platform speed is deliberately not used: it reports 0.0 whenever
/// Doppler is unavailable (indoors, some chipsets), which would pause a
/// runner who is actually moving.
class AutoPauseDetector {
  AutoPauseDetector(this.config);

  final AutoPauseConfig config;
  final List<GpsPoint> _window = [];
  bool _paused = false;
  GpsPoint? _anchor;

  bool get isPaused => _paused;

  AutoPauseChange add(GpsPoint p) {
    final accuracy = p.accuracy;
    if (accuracy != null && accuracy > config.maxAccuracyMeters) {
      return AutoPauseChange.none;
    }

    if (_paused) {
      final a = _anchor!;
      if (Geo.distance(a.lat, a.lon, p.lat, p.lon) >=
          config.resumeDistanceMeters) {
        _paused = false;
        _anchor = null;
        _window
          ..clear()
          ..add(p);
        return AutoPauseChange.resumed;
      }
      return AutoPauseChange.none;
    }

    _window.add(p);
    // Keep the newest point that is at least `stopAfter` old as the oldest
    // entry, so the window always spans just over `stopAfter`.
    while (_window.length > 2 &&
        p.timestamp.difference(_window[1].timestamp) >= config.stopAfter) {
      _window.removeAt(0);
    }

    final oldest = _window.first;
    final span = p.timestamp.difference(oldest.timestamp);
    if (span < config.stopAfter) return AutoPauseChange.none;

    final seconds = span.inMilliseconds / 1000.0;
    final moved = Geo.distance(oldest.lat, oldest.lon, p.lat, p.lon);
    if (moved / seconds < config.stopSpeedMps) {
      _paused = true;
      _anchor = p;
      _window.clear();
      return AutoPauseChange.paused;
    }
    return AutoPauseChange.none;
  }

  void reset() {
    _paused = false;
    _anchor = null;
    _window.clear();
  }
}
