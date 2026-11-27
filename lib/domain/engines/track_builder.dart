import 'dart:math' as math;

import '../../core/utils/geo.dart';
import '../models/gps_point.dart';

/// Builds an annotated track from accepted GPS points.
///
/// Responsibilities:
///  * cumulative distance (Haversine, segment by segment)
///  * elapsed vs moving time (pauses excluded from moving time)
///  * elevation gain with a noise threshold so barometric jitter does not
///    accumulate into fake climb
///  * interpolation of exact distance crossings
class TrackBuilder {
  TrackBuilder({
    this.elevationThresholdMeters = 2.0,
    this.pauseGapSeconds = 20,
  });

  /// Minimum altitude change before it counts toward elevation gain.
  final double elevationThresholdMeters;

  /// A gap longer than this between samples is treated as a pause for
  /// moving-time purposes.
  final int pauseGapSeconds;

  final List<TrackPoint> _points = [];

  /// The last point that actually contributed distance.
  ///
  /// This is deliberately separate from `_points.last`: the filter emits
  /// position-only updates (drift, sub-noise-floor movement) that must appear
  /// on the map but must not reset the distance origin. Measuring from
  /// `_points.last` would silently discard the batched displacement.
  TrackPoint? _lastCredited;

  double _distance = 0;
  Duration _moving = Duration.zero;
  double _elevationGain = 0;
  double? _elevationAnchor;
  double? _smoothedAltitude;
  DateTime? _startTime;
  DateTime? _lastTimestamp;
  DateTime? _pauseStartedAt;

  List<TrackPoint> get points => List.unmodifiable(_points);
  double get distanceMeters => _distance;
  Duration get moving => _moving;
  int get pointCount => _points.length;

  DateTime? get startTime => _startTime;

  Duration elapsedAt(DateTime now) {
    final start = _startTime;
    if (start == null) return Duration.zero;
    return now.difference(start);
  }

  void start(DateTime at) {
    _startTime = at;
    _lastTimestamp = at;
  }

  void pause(DateTime at) {
    _pauseStartedAt = at;
  }

  void resume(DateTime at) {
    final started = _pauseStartedAt;
    if (started != null) {
      _pauseStartedAt = null;
    }
    _lastTimestamp = at;
  }

  /// Adds an accepted point. Returns the new track point, or null when the
  /// point carries no positional information.
  TrackPoint? add(GpsPoint point, {bool creditDistance = true}) {
    final start = _startTime;
    if (start == null) {
      start_(point.timestamp);
    }

    final elapsed = point.timestamp.difference(_startTime!);

    double segment = 0;
    if (creditDistance) {
      final prev = _lastCredited;
      if (prev != null) {
        segment = Geo.distance(prev.lat, prev.lon, point.lat, point.lon);
        // Guard against absurd single-segment values that slipped past the
        // filter (e.g. a resumed session after a long gap).
        final dt = point.timestamp.difference(prev.timestamp).inSeconds;
        if (dt > 0 && segment / dt > 15.0) {
          segment = 0;
        }
      }
    }

    _distance += segment;

    // Moving time: accumulate real deltas, skipping long gaps (pauses).
    final last = _lastTimestamp;
    if (last != null) {
      final delta = point.timestamp.difference(last);
      if (delta.inSeconds <= pauseGapSeconds && delta.inSeconds >= 0) {
        _moving += delta;
      }
    }
    _lastTimestamp = point.timestamp;

    // Elevation gain with hysteresis.
    //
    // Raw altitude is noisy, so we low-pass it first and then only credit a
    // climb once the *smoothed* value has risen past the threshold above the
    // last anchor. The anchor then follows the smoothed value, which means
    // oscillation inside the threshold band never accumulates.
    final alt = point.altitude;
    if (alt != null) {
      final smoothed = _smoothedAltitude == null
          ? alt
          : _smoothedAltitude! + (alt - _smoothedAltitude!) * 0.35;
      _smoothedAltitude = smoothed;

      final anchor = _elevationAnchor;
      if (anchor == null) {
        _elevationAnchor = smoothed;
      } else {
        final diff = smoothed - anchor;
        if (diff >= elevationThresholdMeters) {
          _elevationGain += diff;
          _elevationAnchor = smoothed;
        } else if (diff <= -elevationThresholdMeters) {
          _elevationAnchor = smoothed;
        }
      }
    }

    final tp = TrackPoint(
      point: point,
      cumulativeMeters: _distance,
      elapsed: elapsed,
      moving: _moving,
      elevationGain: _elevationGain,
    );
    _points.add(tp);
    if (creditDistance) _lastCredited = tp;
    return tp;
  }

  void start_(DateTime at) {
    _startTime = at;
    _lastTimestamp = at;
  }

  /// Rebuilds the builder from a persisted point list (session recovery).
  void restore(List<GpsPoint> raw, {DateTime? startedAt}) {
    reset();
    if (raw.isEmpty) return;
    _startTime = startedAt ?? raw.first.timestamp;
    _lastTimestamp = _startTime;
    for (final p in raw) {
      add(p);
    }
  }

  /// Loads already-computed track points (as stored in the database) without
  /// re-crediting distance. A live recording credits distance in batches
  /// through the GPS noise filter; replaying raw fixes would shift effort
  /// times by a second or so, so analysis of saved runs uses this instead.
  void restoreAnnotated(List<TrackPoint> points) {
    reset();
    if (points.isEmpty) return;
    _points.addAll(points);
    _startTime = points.first.timestamp;
    _lastTimestamp = points.last.timestamp;
    _lastCredited = points.last;
    _distance = points.last.cumulativeMeters;
    _moving = points.last.moving;
    _elevationGain = points.last.elevationGain;
  }

  void reset() {
    _points.clear();
    _lastCredited = null;
    _distance = 0;
    _moving = Duration.zero;
    _elevationGain = 0;
    _elevationAnchor = null;
    _smoothedAltitude = null;
    _startTime = null;
    _lastTimestamp = null;
    _pauseStartedAt = null;
  }

  /// Interpolates the exact timestamp at which [targetMeters] was reached.
  ///
  /// Returns null when the track never reaches that distance.
  DistanceCrossing? crossingAt(double targetMeters) {
    if (_points.isEmpty || targetMeters > _distance) return null;
    if (targetMeters <= 0) {
      final first = _points.first;
      return DistanceCrossing(
        meters: 0,
        timestamp: first.timestamp,
        moving: Duration.zero,
        lat: first.lat,
        lon: first.lon,
      );
    }

    // Binary search for the first point at or beyond the target.
    var lo = 0;
    var hi = _points.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) ~/ 2;
      if (_points[mid].cumulativeMeters < targetMeters) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }

    final after = _points[lo];
    if (lo == 0) {
      return DistanceCrossing(
        meters: targetMeters,
        timestamp: after.timestamp,
        moving: after.moving,
        lat: after.lat,
        lon: after.lon,
      );
    }

    final before = _points[lo - 1];
    final span = after.cumulativeMeters - before.cumulativeMeters;
    final t = span <= 0 ? 0.0 : (targetMeters - before.cumulativeMeters) / span;
    final clamped = t.clamp(0.0, 1.0);

    final (lat, lon) = Geo.interpolate(
      before.lat,
      before.lon,
      after.lat,
      after.lon,
      clamped,
    );

    final msBefore = before.timestamp.millisecondsSinceEpoch;
    final msAfter = after.timestamp.millisecondsSinceEpoch;
    final ts = DateTime.fromMillisecondsSinceEpoch(
      (msBefore + (msAfter - msBefore) * clamped).round(),
    );

    final movingMs = before.moving.inMilliseconds +
        ((after.moving.inMilliseconds - before.moving.inMilliseconds) * clamped)
            .round();

    return DistanceCrossing(
      meters: targetMeters,
      timestamp: ts,
      moving: Duration(milliseconds: movingMs),
      lat: lat,
      lon: lon,
    );
  }

  /// Time taken to cover [meters] starting at [fromMeters].
  Duration? durationBetween(double fromMeters, double toMeters) {
    final a = crossingAt(fromMeters);
    final b = crossingAt(toMeters);
    if (a == null || b == null) return null;
    return b.moving - a.moving;
  }

  /// Highest recorded altitude, or 0 when no altitude data exists.
  double get maxElevation {
    final alts = _points
        .map((p) => p.point.altitude)
        .whereType<double>()
        .toList();
    if (alts.isEmpty) return 0;
    return alts.reduce(math.max);
  }

  /// Lowest recorded altitude, or 0 when no altitude data exists.
  double get minElevation {
    final alts = _points
        .map((p) => p.point.altitude)
        .whereType<double>()
        .toList();
    if (alts.isEmpty) return 0;
    return alts.reduce(math.min);
  }

  /// Peak instantaneous speed in km/h, measured over a short window so a
  /// single noisy fix cannot define the maximum.
  double get maxSpeedKmh {
    if (_points.length < 3) return 0;
    var best = 0.0;
    for (var i = 1; i < _points.length; i++) {
      final prev = _points[i - 1];
      final cur = _points[i];
      final dt = (cur.moving - prev.moving).inMilliseconds / 1000.0;
      final dd = cur.cumulativeMeters - prev.cumulativeMeters;
      if (dt <= 0 || dd <= 0) continue;
      final kmh = (dd / dt) * 3.6;
      // Ignore physically implausible spikes.
      if (kmh > 45) continue;
      if (kmh > best) best = kmh;
    }
    return best;
  }

  /// Average GPS accuracy across accepted points.
  double get averageAccuracy {
    final accuracies = _points
        .map((p) => p.accuracy)
        .whereType<double>()
        .where((a) => a > 0)
        .toList();
    if (accuracies.isEmpty) return 0;
    return accuracies.reduce((a, b) => a + b) / accuracies.length;
  }

  /// Smoothed instantaneous pace (seconds/km) over the trailing window.
  double currentPace({int windowMeters = 60}) {
    if (_points.length < 2) return 0;
    final last = _points.last;
    final target = last.cumulativeMeters - windowMeters;
    if (target <= 0) {
      final first = _points.first;
      final dt = last.moving.inMilliseconds - first.moving.inMilliseconds;
      final dd = last.cumulativeMeters - first.cumulativeMeters;
      if (dt <= 0 || dd <= 1) return 0;
      return (dt / 1000.0) / (dd / 1000.0);
    }
    final start = crossingAt(target);
    if (start == null) return 0;
    final dt = last.moving.inMilliseconds - start.moving.inMilliseconds;
    final dd = last.cumulativeMeters - start.meters;
    if (dt <= 0 || dd <= 1) return 0;
    return (dt / 1000.0) / (dd / 1000.0);
  }

  /// Best pace over any [windowMeters] stretch so far.
  double bestPace({int windowMeters = 400}) {
    if (_points.length < 2) return 0;
    if (_distance < windowMeters) return currentPace(windowMeters: 60);
    double best = double.infinity;
    var cursor = 0.0;
    while (cursor + windowMeters <= _distance) {
      final d = durationBetween(cursor, cursor + windowMeters);
      if (d != null && d.inMilliseconds > 0) {
        final pace = (d.inMilliseconds / 1000.0) / (windowMeters / 1000.0);
        if (pace < best) best = pace;
      }
      cursor += windowMeters / 2;
    }
    return best.isFinite ? best : 0;
  }

  double get averagePace {
    if (_distance < 10 || _moving.inMilliseconds <= 0) return 0;
    return (_moving.inMilliseconds / 1000.0) / (_distance / 1000.0);
  }

  double get averageSpeedKmh {
    if (_moving.inSeconds <= 0) return 0;
    return (_distance / 1000.0) / (_moving.inSeconds / 3600.0);
  }

  /// Rolling pace series sampled every [stepMeters] for charts.
  List<(double, double)> paceSeries({double stepMeters = 100}) {
    final out = <(double, double)>[];
    if (_distance < stepMeters) return out;
    var cursor = 0.0;
    while (cursor + stepMeters <= _distance) {
      final d = durationBetween(cursor, cursor + stepMeters);
      if (d != null && d.inMilliseconds > 0) {
        final pace = (d.inMilliseconds / 1000.0) / (stepMeters / 1000.0);
        out.add((cursor + stepMeters / 2, pace));
      }
      cursor += stepMeters;
    }
    return out;
  }

  /// Elevation series sampled at each point (decimated for charting).
  List<(double, double)> elevationSeries({int maxPoints = 120}) {
    final withAlt = _points.where((p) => p.point.altitude != null).toList();
    if (withAlt.length < 2) return const [];
    final step = math.max(1, withAlt.length ~/ maxPoints);
    final out = <(double, double)>[];
    for (var i = 0; i < withAlt.length; i += step) {
      out.add((withAlt[i].cumulativeMeters, withAlt[i].point.altitude!));
    }
    final last = withAlt.last;
    if (out.isEmpty || out.last.$1 != last.cumulativeMeters) {
      out.add((last.cumulativeMeters, last.point.altitude!));
    }
    return out;
  }
}
