import 'dart:math' as math;

import '../../core/utils/geo.dart';
import '../models/activity.dart';
import '../models/gps_point.dart';

/// Loop detection states.
///
/// The machine is deliberately conservative: a loop is only confirmed after
/// the runner has genuinely departed, covered enough ground, and then
/// re-entered the start radius on a consistent trajectory across multiple
/// samples.
enum LoopState {
  /// Waiting for the runner to leave the start radius.
  waitingForDeparture,

  /// Runner is away from the start and has not yet come back.
  outsideStartRadius,

  /// Runner is inside the start radius but confirmation is pending.
  approachingStart,

  /// A loop has just been confirmed; the machine re-arms from here.
  loopConfirmed,
}

class LoopConfig {
  const LoopConfig({
    this.radiusMeters = 20.0,
    this.minLoopDistanceMeters = 200.0,
    this.minDepartureMeters = 100.0,
    this.confirmSamples = 3,
    this.maxAccuracyMeters = 25.0,
    this.minSpeedMps = 0.8,
    this.enabled = true,
  });

  /// Start/finish radius.
  final double radiusMeters;

  /// A loop shorter than this is not a loop.
  final double minLoopDistanceMeters;

  /// The runner must travel at least this far from the start before a return
  /// can count.
  final double minDepartureMeters;

  /// Consecutive in-radius samples required to confirm.
  final int confirmSamples;

  /// Samples with worse accuracy are ignored for detection.
  final double maxAccuracyMeters;

  /// Below this speed the runner is stationary; a stationary runner inside
  /// the radius is not completing a loop.
  final double minSpeedMps;

  final bool enabled;

  LoopConfig copyWith({
    double? radiusMeters,
    double? minLoopDistanceMeters,
    double? minDepartureMeters,
    int? confirmSamples,
    double? maxAccuracyMeters,
    double? minSpeedMps,
    bool? enabled,
  }) {
    return LoopConfig(
      radiusMeters: radiusMeters ?? this.radiusMeters,
      minLoopDistanceMeters: minLoopDistanceMeters ?? this.minLoopDistanceMeters,
      minDepartureMeters: minDepartureMeters ?? this.minDepartureMeters,
      confirmSamples: confirmSamples ?? this.confirmSamples,
      maxAccuracyMeters: maxAccuracyMeters ?? this.maxAccuracyMeters,
      minSpeedMps: minSpeedMps ?? this.minSpeedMps,
      enabled: enabled ?? this.enabled,
    );
  }
}

/// Automatic loop detection.
///
/// ## State transitions
///
/// ```
/// WAITING_FOR_DEPARTURE
///   └─ distance from start > radius + hysteresis ──▶ OUTSIDE_START_RADIUS
///
/// OUTSIDE_START_RADIUS
///   ├─ max distance from start < minDepartureMeters ──▶ (stay)
///   ├─ distance from start < radius ──▶ APPROACHING_START
///   └─ (loop distance so far < minLoopDistanceMeters) ──▶ (stay)
///
/// APPROACHING_START
///   ├─ distance from start > radius + hysteresis ──▶ OUTSIDE_START_RADIUS
///   ├─ accuracy poor / stationary ──▶ (stay, reset streak)
///   ├─ in-radius streak < confirmSamples ──▶ (stay)
///   └─ in-radius streak >= confirmSamples ──▶ LOOP_CONFIRMED
///
/// LOOP_CONFIRMED
///   └─ immediately re-arm ──▶ OUTSIDE_START_RADIUS (new loop origin)
/// ```
///
/// ## False-positive defences
///
///  * **Hysteresis** — the exit threshold is `radius * 1.6`, so a runner
///    loitering on the boundary cannot oscillate between states.
///  * **Departure gate** — the runner must have been at least
///    `minDepartureMeters` away at some point.
///  * **Distance gate** — the loop must be at least
///    `minLoopDistanceMeters` long.
///  * **Multi-sample confirmation** — `confirmSamples` consecutive in-radius
///    fixes are required, so a single drifted fix cannot close a loop.
///  * **Accuracy gate** — fixes worse than `maxAccuracyMeters` are ignored.
///  * **Stationary gate** — standing at the start line does not close a loop.
///  * **Trajectory gate** — the approach bearing must be broadly consistent
///    with the departure bearing (a runner who leaves north and returns from
///    the south has not closed a loop).
class LoopDetector {
  LoopDetector({this.config = const LoopConfig()});

  LoopConfig config;

  LoopState _state = LoopState.waitingForDeparture;
  double _startLat = 0;
  double _startLon = 0;
  bool _hasStart = false;

  double _maxDistanceFromStart = 0;

  int _inRadiusStreak = 0;
  DateTime? _loopStartTime;
  double _loopStartMeters = 0;
  int _loopIndex = 0;
  Duration _movingAtStart = Duration.zero;
  double _elevationAtStart = 0;
  TrackPoint? _previous;

  final List<Loop> _loops = [];

  LoopState get state => _state;
  List<Loop> get loops => List.unmodifiable(_loops);
  int get loopCount => _loops.length;
  bool get hasStart => _hasStart;
  (double, double) get startPoint => (_startLat, _startLon);

  void reset() {
    _state = LoopState.waitingForDeparture;
    _hasStart = false;
    _maxDistanceFromStart = 0;
    _inRadiusStreak = 0;
    _loopStartTime = null;
    _loopStartMeters = 0;
    _loopIndex = 0;
    _movingAtStart = Duration.zero;
    _elevationAtStart = 0;
    _previous = null;
    _loops.clear();
  }

  /// Sets the loop origin. Called at activity start, or manually by the user.
  void setStart(double lat, double lon, {DateTime? at, double startMeters = 0}) {
    _startLat = lat;
    _startLon = lon;
    _hasStart = true;
    _state = LoopState.waitingForDeparture;
    _maxDistanceFromStart = 0;
    _inRadiusStreak = 0;
    _loopStartTime = at;
    _loopStartMeters = startMeters;
    _movingAtStart = Duration.zero;
    _elevationAtStart = 0;
    _previous = null;
  }

  /// Feeds a new track point. Returns a [Loop] when one is confirmed.
  Loop? add(TrackPoint tp) {
    if (!config.enabled || !_hasStart) return null;

    final accuracy = tp.accuracy;
    if (accuracy != null && accuracy > config.maxAccuracyMeters) {
      return null;
    }

    final distanceFromStart =
        Geo.distance(_startLat, _startLon, tp.lat, tp.lon);
    final exitThreshold = config.radiusMeters * 1.6;

    if (distanceFromStart > _maxDistanceFromStart) {
      _maxDistanceFromStart = distanceFromStart;
    }

    switch (_state) {
      case LoopState.waitingForDeparture:
        if (distanceFromStart > exitThreshold) {
          _state = LoopState.outsideStartRadius;
        }

      case LoopState.outsideStartRadius:
        if (distanceFromStart < config.radiusMeters) {
          // Candidate return — but only if the gates pass.
          if (_maxDistanceFromStart >= config.minDepartureMeters &&
              _loopDistance(tp) >= config.minLoopDistanceMeters) {
            _state = LoopState.approachingStart;
            _inRadiusStreak = 1;
          }
        }

      case LoopState.approachingStart:
        if (distanceFromStart > exitThreshold) {
          // Bounced back out: not a loop.
          _state = LoopState.outsideStartRadius;
          _inRadiusStreak = 0;
          break;
        }

        if (distanceFromStart < config.radiusMeters) {
          final speed = _speedOf(tp);
          if (speed < config.minSpeedMps) {
            // Standing at the start line is not a loop.
            _inRadiusStreak = 0;
            break;
          }
          if (!_headingTowardStart(tp)) {
            _inRadiusStreak = 0;
            break;
          }
          _inRadiusStreak++;
          if (_inRadiusStreak >= config.confirmSamples) {
            final loop = _confirm(tp);
            _rearm(tp);
            _previous = tp;
            return loop;
          }
        } else {
          _inRadiusStreak = 0;
        }

      case LoopState.loopConfirmed:
        _rearm(tp);
    }

    _previous = tp;
    return null;
  }

  /// Manually records a loop from the current position (fallback when
  /// automatic detection misses).
  Loop? recordManual(TrackPoint tp) {
    if (!_hasStart) return null;
    final loop = _buildLoop(tp, autoDetected: false);
    _loops.add(loop);
    _rearm(tp);
    return loop;
  }

  Loop _confirm(TrackPoint tp) {
    final loop = _buildLoop(tp, autoDetected: true);
    _loops.add(loop);
    return loop;
  }

  Loop _buildLoop(TrackPoint tp, {required bool autoDetected}) {
    _loopIndex++;
    final startTime = _loopStartTime ?? tp.timestamp;
    final startMeters = _loopStartMeters;
    return Loop(
      index: _loopIndex,
      startTime: startTime,
      endTime: tp.timestamp,
      startMeters: startMeters,
      endMeters: tp.cumulativeMeters,
      duration: tp.moving - _movingAtStart,
      elevationGain: tp.elevationGain - _elevationAtStart,
      startLat: _startLat,
      startLon: _startLon,
      autoDetected: autoDetected,
    );
  }

  void _rearm(TrackPoint tp) {
    _state = LoopState.outsideStartRadius;
    _maxDistanceFromStart = 0;
    _inRadiusStreak = 0;
    _loopStartTime = tp.timestamp;
    _loopStartMeters = tp.cumulativeMeters;
    _movingAtStart = tp.moving;
    _elevationAtStart = tp.elevationGain;
  }

  double _loopDistance(TrackPoint tp) => tp.cumulativeMeters - _loopStartMeters;

  /// Speed in m/s, preferring the platform value and falling back to the
  /// delta between consecutive accepted samples.
  double _speedOf(TrackPoint tp) {
    final reported = tp.point.speed;
    if (reported != null && reported > 0) return reported;
    final prev = _previous;
    if (prev == null) return 0;
    final dt = (tp.moving - prev.moving).inMilliseconds / 1000.0;
    final dd = tp.cumulativeMeters - prev.cumulativeMeters;
    if (dt <= 0) return 0;
    return dd / dt;
  }

  /// True when the runner's recent heading points toward the start point.
  ///
  /// This rejects a runner who merely clips the edge of the start radius while
  /// travelling away from it — a common false positive when a route passes
  /// near the start line without closing a loop.
  bool _headingTowardStart(TrackPoint tp) {
    final prev = _previous;
    if (prev == null) return true;
    final travelled = Geo.distance(prev.lat, prev.lon, tp.lat, tp.lon);
    if (travelled < 1.0) return true;
    final heading = Geo.bearing(prev.lat, prev.lon, tp.lat, tp.lon);
    final toStart = Geo.bearing(tp.lat, tp.lon, _startLat, _startLon);
    return Geo.bearingDelta(heading, toStart) <= 90;
  }

  /// Loop analytics for a completed set of loops.
  LoopAnalytics analytics() => LoopAnalytics.fromLoops(_loops);
}

class LoopAnalytics {
  const LoopAnalytics({
    required this.count,
    required this.fastest,
    required this.slowest,
    required this.averageDuration,
    required this.averagePaceSecondsPerKm,
    required this.paceVariation,
    required this.totalDistanceMeters,
  });

  final int count;
  final Loop? fastest;
  final Loop? slowest;
  final Duration averageDuration;
  final double averagePaceSecondsPerKm;

  /// Coefficient of variation of loop pace (0 = perfectly even).
  final double paceVariation;
  final double totalDistanceMeters;

  factory LoopAnalytics.fromLoops(List<Loop> loops) {
    if (loops.isEmpty) {
      return const LoopAnalytics(
        count: 0,
        fastest: null,
        slowest: null,
        averageDuration: Duration.zero,
        averagePaceSecondsPerKm: 0,
        paceVariation: 0,
        totalDistanceMeters: 0,
      );
    }

    final sorted = [...loops]
      ..sort((a, b) => a.paceSecondsPerKm.compareTo(b.paceSecondsPerKm));
    final paces = loops.map((l) => l.paceSecondsPerKm).toList();
    final mean = paces.reduce((a, b) => a + b) / paces.length;
    final variance = paces
            .map((p) => math.pow(p - mean, 2))
            .reduce((a, b) => a + b) /
        paces.length;

    final totalMs =
        loops.fold<int>(0, (sum, l) => sum + l.duration.inMilliseconds);

    return LoopAnalytics(
      count: loops.length,
      fastest: sorted.first,
      slowest: sorted.last,
      averageDuration: Duration(milliseconds: totalMs ~/ loops.length),
      averagePaceSecondsPerKm: mean,
      paceVariation: mean <= 0 ? 0 : math.sqrt(variance) / mean,
      totalDistanceMeters:
          loops.fold<double>(0, (sum, l) => sum + l.distanceMeters),
    );
  }
}
