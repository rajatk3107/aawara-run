import 'route_geometry.dart';
import 'route_privacy.dart';

sealed class RouteEvent {
  const RouteEvent();
}

class OffRoute extends RouteEvent {
  const OffRoute();
}

class BackOnRoute extends RouteEvent {
  const BackOnRoute();
}

class RouteFinished extends RouteEvent {
  const RouteFinished();
}

/// Tracks a runner along a route: how far along, how far off, and when
/// they leave it, come back or reach the end.
class RouteFollower {
  RouteFollower(List<RoutePoint> route) : _line = RouteLine(route);

  final RouteLine _line;

  /// Off route after this long more than [offAt] metres away.
  static const offAt = 40.0;
  static const offFor = Duration(seconds: 10);

  /// Back on route once within this (less than [offAt], so it can't flap).
  static const backAt = 30.0;

  /// Finished within this of the end.
  static const finishSlack = 30.0;

  /// How far progress may look behind, and ahead per second since the
  /// last fix (fast enough for a ride), so GPS drift can't jump it to a
  /// neighbouring stretch such as the way back of an out-and-back.
  static const _behind = 50.0;
  static const _aheadBase = 50.0;
  static const _aheadPerSecond = 15.0;

  double _progress = 0;
  double _offBy = double.infinity;
  bool _started = false;
  bool _offRoute = false;
  bool _finished = false;
  DateTime? _offSince;
  DateTime? _lastFix;

  double get length => _line.length;
  double get progress => _progress;
  double get remaining => (length - _progress).clamp(0, length);

  /// Distance from the nearest part of the route, in metres.
  double get offBy => _offBy;

  /// True once the runner has first reached the route.
  bool get started => _started;
  bool get offRoute => _offRoute;
  bool get finished => _finished;

  List<RouteEvent> update(double lat, double lon, DateTime at) {
    final dt = _lastFix == null
        ? 0.0
        : at.difference(_lastFix!).inMilliseconds / 1000;
    _lastFix = at;
    final (off, globalAlong) = _line.nearest(lat, lon);
    _offBy = off;

    // Progress: prefer the stretch just ahead; else anywhere close.
    final ahead = _aheadBase + _aheadPerSecond * (dt < 0 ? 0 : dt);
    final (wOff, wAlong) = _line.nearest(
      lat,
      lon,
      from: _progress - _behind,
      to: _progress + ahead,
    );
    final candidate = wOff <= offAt
        ? wAlong
        : off <= offAt
        ? globalAlong
        : null;
    if (candidate != null && candidate > _progress) _progress = candidate;

    final events = <RouteEvent>[];
    if (!_started) {
      if (off > offAt) return events;
      _started = true;
    }
    if (_finished) return events;

    if (_offRoute) {
      if (off <= backAt) {
        _offRoute = false;
        _offSince = null;
        events.add(const BackOnRoute());
      }
    } else if (off > offAt) {
      _offSince ??= at;
      if (at.difference(_offSince!) >= offFor) {
        _offRoute = true;
        events.add(const OffRoute());
      }
    } else {
      _offSince = null;
    }

    if (!_offRoute && _progress >= length - finishSlack) {
      final (endOff, _) = _line.nearest(lat, lon, from: length - finishSlack);
      if (endOff <= offAt) {
        _finished = true;
        events.add(const RouteFinished());
      }
    }
    return events;
  }
}
