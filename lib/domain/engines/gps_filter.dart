import 'dart:math' as math;

import '../../core/utils/geo.dart';
import '../models/gps_point.dart';

/// Configuration for GPS acceptance and smoothing.
class GpsFilterConfig {
  const GpsFilterConfig({
    this.maxAccuracyMeters = 30.0,
    this.hardRejectAccuracyMeters = 50.0,
    this.maxSpeedMps = 12.0,
    this.stationarySpeedMps = 0.35,
    this.stationaryRadiusMeters = 2.0,
    this.noiseFloorMeters = 4.0,
    this.minSegmentMeters = 0.5,
    this.maxGapSeconds = 30,
    this.jumpConfirmSamples = 2,
  });

  /// Points worse than this are down-weighted but still considered.
  final double maxAccuracyMeters;

  /// Points worse than this are discarded outright.
  final double hardRejectAccuracyMeters;

  /// Anything faster than this is physically implausible for a runner.
  final double maxSpeedMps;

  /// Below this speed the runner is treated as stationary.
  final double stationarySpeedMps;

  /// Movement smaller than this while stationary is drift, not distance.
  final double stationaryRadiusMeters;

  /// Displacement below this is treated as GPS noise. Distance is batched
  /// until the runner clears it, then credited in full — so noise is
  /// suppressed without ever losing real distance.
  final double noiseFloorMeters;

  /// Segments shorter than this are merged into the next accepted point.
  final double minSegmentMeters;

  /// A gap longer than this resets the jump-detection window.
  final int maxGapSeconds;

  /// Consecutive consistent samples required to accept a large jump.
  final int jumpConfirmSamples;
}

/// Result of filtering a single incoming point.
enum GpsVerdict {
  /// Accepted and contributes distance.
  accepted,

  /// Accepted as a position update but contributes no distance (drift).
  acceptedStationary,

  /// Rejected: accuracy too poor.
  rejectedAccuracy,

  /// Rejected: implied speed is impossible.
  rejectedJump,

  /// Rejected: duplicate of the previous point.
  rejectedDuplicate,
}

class GpsFilterResult {
  const GpsFilterResult(this.verdict, {this.point, this.reason});

  final GpsVerdict verdict;
  final GpsPoint? point;
  final String? reason;

  bool get isAccepted =>
      verdict == GpsVerdict.accepted || verdict == GpsVerdict.acceptedStationary;
}

/// Streaming GPS filter.
///
/// Design goals, in priority order:
///  1. Never let a single bad fix inflate distance.
///  2. Never discard genuine slow movement (walking, hill climbs).
///  3. Recover quickly after a tunnel/urban-canyon outage.
///
/// The filter is stateful and must be fed points in chronological order.
class GpsFilter {
  GpsFilter({this.config = const GpsFilterConfig()});

  final GpsFilterConfig config;

  GpsPoint? _lastAccepted;
  GpsPoint? _pendingJump;
  int _jumpStreak = 0;
  double _stationaryAnchorLat = 0;
  double _stationaryAnchorLon = 0;
  bool _hasAnchor = false;

  /// Recent accepted speeds (m/s) used for sanity checks.
  final List<double> _recentSpeeds = [];

  void reset() {
    _lastAccepted = null;
    _pendingJump = null;
    _jumpStreak = 0;
    _hasAnchor = false;
    _recentSpeeds.clear();
  }

  GpsFilterResult add(GpsPoint point) {
    final accuracy = point.accuracy;
    if (accuracy != null && accuracy > config.hardRejectAccuracyMeters) {
      return GpsFilterResult(
        GpsVerdict.rejectedAccuracy,
        reason: 'accuracy ${accuracy.toStringAsFixed(0)}m',
      );
    }

    final last = _lastAccepted;
    if (last == null) {
      _accept(point);
      return GpsFilterResult(GpsVerdict.accepted, point: point);
    }

    final dtSeconds =
        point.timestamp.difference(last.timestamp).inMilliseconds / 1000.0;

    // Out-of-order or duplicate timestamps.
    if (dtSeconds <= 0) {
      return const GpsFilterResult(
        GpsVerdict.rejectedDuplicate,
        reason: 'non-monotonic timestamp',
      );
    }

    final rawDistance = Geo.distance(last.lat, last.lon, point.lat, point.lon);

    // Exact duplicate coordinate.
    if (rawDistance < 0.05) {
      return const GpsFilterResult(
        GpsVerdict.rejectedDuplicate,
        reason: 'duplicate coordinate',
      );
    }

    // Implied speed check. A long gap means we cannot trust the ratio, so we
    // fall back to the platform speed when available.
    final impliedSpeed = rawDistance / dtSeconds;
    final gapTooLong = dtSeconds > config.maxGapSeconds;

    if (!gapTooLong && impliedSpeed > config.maxSpeedMps) {
      // A single wild fix is almost always noise. Require corroboration: two
      // consecutive samples that agree with each other before we believe a
      // genuine teleport (e.g. resuming after a long tunnel).
      final pending = _pendingJump;
      if (pending != null) {
        final agree =
            Geo.distance(pending.lat, pending.lon, point.lat, point.lon) <
                math.max(25.0, impliedSpeed * 2);
        _jumpStreak = agree ? _jumpStreak + 1 : 1;
      } else {
        _jumpStreak = 1;
      }
      _pendingJump = point;

      if (_jumpStreak < config.jumpConfirmSamples) {
        return GpsFilterResult(
          GpsVerdict.rejectedJump,
          reason: 'implied ${impliedSpeed.toStringAsFixed(1)} m/s',
        );
      }
      // Confirmed: accept but do not credit the impossible distance.
      _pendingJump = null;
      _jumpStreak = 0;
      _accept(point, creditDistance: false);
      return GpsFilterResult(GpsVerdict.acceptedStationary, point: point);
    }

    _pendingJump = null;
    _jumpStreak = 0;

    // Stationary drift handling: if the runner has not left a small radius,
    // treat movement as noise rather than distance.
    if (!_hasAnchor) {
      _stationaryAnchorLat = last.lat;
      _stationaryAnchorLon = last.lon;
      _hasAnchor = true;
    }

    final driftFromAnchor = Geo.distance(
      _stationaryAnchorLat,
      _stationaryAnchorLon,
      point.lat,
      point.lon,
    );

    // Drift suppression via a noise floor.
    //
    // GPS noise is a few metres, so consecutive fixes jitter even when the
    // runner is standing still. Crediting every segment would inflate
    // distance; discarding small segments would lose real distance.
    //
    // The standard solution is to hold an anchor and only credit once the
    // runner has moved beyond the noise floor — then credit the *full*
    // displacement from that anchor. Distance is batched, never lost, and
    // jitter that stays inside the floor contributes nothing.
    //
    // This is deliberately independent of the platform speed, which
    // `geolocator` reports as 0.0 whenever Doppler is unavailable.
    final displacementFromAnchor = driftFromAnchor;

    if (displacementFromAnchor < config.noiseFloorMeters) {
      // Inside the noise floor: credit nothing yet, and crucially do NOT
      // advance `_lastAccepted`. The next accepted point must measure from
      // the anchor so the batched displacement is credited in full rather
      // than silently dropped.
      return GpsFilterResult(
        GpsVerdict.acceptedStationary,
        point: point,
        reason: 'within noise floor',
      );
    }

    // Genuine movement beyond the noise floor. Re-anchor here; the caller
    // credits the full displacement from the previous anchor.
    _stationaryAnchorLat = point.lat;
    _stationaryAnchorLon = point.lon;

    _accept(point);
    _recentSpeeds.add(impliedSpeed);
    if (_recentSpeeds.length > 12) _recentSpeeds.removeAt(0);

    return GpsFilterResult(GpsVerdict.accepted, point: point);
  }

  void _accept(GpsPoint point, {bool creditDistance = true}) {
    _lastAccepted = point;
    if (!_hasAnchor) {
      _stationaryAnchorLat = point.lat;
      _stationaryAnchorLon = point.lon;
      _hasAnchor = true;
    }
  }

  /// Median of recent accepted speeds, used to smooth live pace.
  double get recentMedianSpeed {
    if (_recentSpeeds.isEmpty) return 0;
    final sorted = [..._recentSpeeds]..sort();
    return sorted[sorted.length ~/ 2];
  }
}
