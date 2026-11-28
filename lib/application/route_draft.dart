import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/routing/elevation_service.dart';
import '../data/routing/road_router.dart';
import '../domain/engines/route_geometry.dart';
import '../domain/engines/route_privacy.dart';

/// A route being drawn: tapped waypoints and the leg between each pair,
/// snapped to footpaths and roads or straight.
class RouteDraft extends ChangeNotifier {
  RouteDraft(this._router, this._heights);

  final RoadRouter _router;
  final ElevationService _heights;

  /// Snap legs added from now on.
  bool get snap => _snap;
  set snap(bool value) {
    _snap = value;
    notifyListeners();
  }

  bool _snap = true;

  final _waypoints = <RoutePoint>[];
  final _legs = <List<RoutePoint>>[];
  Future<void> _queue = Future.value();
  int _pending = 0;
  int _heightRun = 0;

  List<RoutePoint> get waypoints => List.unmodifiable(_waypoints);

  /// The whole route, legs joined.
  List<RoutePoint> get points {
    if (_legs.isEmpty) return [..._waypoints];
    return [..._legs.first, for (final leg in _legs.skip(1)) ...leg.skip(1)];
  }

  double get meters => RouteGeometry.length(points);

  /// Total climb; null while unknown (loading, offline, too short).
  double? get gain => _gain;
  double? _gain;
  bool get loadingHeights => _loadingHeights;
  bool _loadingHeights = false;

  /// True once a snapped leg had to be drawn straight.
  bool get fellBack => _fellBack;
  bool _fellBack = false;

  /// A leg is being worked out.
  bool get busy => _pending > 0;

  bool get canSave => _waypoints.length >= 2 && !busy;

  /// Adds a waypoint and the leg to it. Taps are handled in order.
  Future<void> add(RoutePoint p) {
    final step = _enqueue(() async {
      if (_waypoints.isNotEmpty) {
        final from = _waypoints.last;
        List<RoutePoint>? leg;
        if (_snap) {
          leg = await _router.route(from, p);
          if (leg == null) _fellBack = true;
        }
        _legs.add(leg ?? [from, p]);
      }
      _waypoints.add(p);
    });
    return step.then((_) => refreshHeights());
  }

  /// Takes back the last waypoint and its leg.
  Future<void> undo() {
    final step = _enqueue(() async {
      if (_waypoints.isEmpty) return;
      _waypoints.removeLast();
      if (_legs.isNotEmpty) _legs.removeLast();
    });
    return step.then((_) => refreshHeights());
  }

  void clear() {
    _waypoints.clear();
    _legs.clear();
    _gain = null;
    _loadingHeights = false;
    _heightRun++;
    notifyListeners();
  }

  /// Looks up the climb for the current route (newest request wins).
  Future<void> refreshHeights() async {
    final run = ++_heightRun;
    final pts = points;
    _gain = null;
    if (pts.length < 2) {
      _loadingHeights = false;
      notifyListeners();
      return;
    }
    _loadingHeights = true;
    notifyListeners();
    final every = math.max(25.0, RouteGeometry.length(pts) / 99);
    final heights = await _heights.elevations(RouteGeometry.sample(pts, every));
    if (run != _heightRun) return;
    _gain = heights == null ? null : RouteGeometry.gain(heights);
    _loadingHeights = false;
    notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    // A snap request may finish after the builder has closed.
    if (!_disposed) super.notifyListeners();
  }

  Future<void> _enqueue(Future<void> Function() job) {
    _pending++;
    notifyListeners();
    final step = _queue.then((_) => job()).whenComplete(() {
      _pending--;
      notifyListeners();
    });
    _queue = step.catchError((_) {});
    return step;
  }
}
