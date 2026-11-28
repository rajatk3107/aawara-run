import 'dart:math' as math;

import '../../core/utils/geo.dart';
import 'route_privacy.dart';

/// Measurements on a route polyline.
abstract final class RouteGeometry {
  /// Length in metres.
  static double length(List<RoutePoint> points) {
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      final (a, b) = (points[i - 1], points[i]);
      total += Geo.distance(a.$1, a.$2, b.$1, b.$2);
    }
    return total;
  }

  /// Points every [every] metres along the route, always keeping both ends.
  static List<RoutePoint> sample(List<RoutePoint> points, double every) {
    if (points.length < 2 || every <= 0) return [...points];
    final total = length(points);
    final out = <RoutePoint>[points.first];
    var target = every;
    var walked = 0.0;
    for (var i = 1; i < points.length && target < total - 0.5; i++) {
      final (a, b) = (points[i - 1], points[i]);
      final seg = Geo.distance(a.$1, a.$2, b.$1, b.$2);
      while (seg > 0 && target <= walked + seg && target < total - 0.5) {
        final t = (target - walked) / seg;
        out.add(Geo.interpolate(a.$1, a.$2, b.$1, b.$2, t));
        target += every;
      }
      walked += seg;
    }
    out.add(points.last);
    return out;
  }

  /// Indices of the points to keep so consecutive kept points are at
  /// least [every] metres apart (always keeps both ends).
  static List<int> thinIndices(List<RoutePoint> points, {double every = 10}) {
    if (points.length <= 2) return [for (var i = 0; i < points.length; i++) i];
    final keep = <int>[0];
    for (var i = 1; i < points.length - 1; i++) {
      final a = points[keep.last], b = points[i];
      if (Geo.distance(a.$1, a.$2, b.$1, b.$2) >= every) keep.add(i);
    }
    keep.add(points.length - 1);
    return keep;
  }

  /// Total climb: the sum of every rise between samples.
  static double gain(List<double> elevations) {
    var up = 0.0;
    for (var i = 1; i < elevations.length; i++) {
      final d = elevations[i] - elevations[i - 1];
      if (d > 0) up += d;
    }
    return up;
  }

  /// How far [p] is from the route, and how far along the route the
  /// closest point is (metres).
  static (double, double) nearest(List<RoutePoint> points, RoutePoint p) =>
      RouteLine(points).nearest(p.$1, p.$2);
}

/// A route projected to metres around its first point, with the distance
/// along it at each vertex.
class RouteLine {
  RouteLine(List<RoutePoint> points)
    : _lat0 = points.isEmpty ? 0 : points.first.$1,
      _lon0 = points.isEmpty ? 0 : points.first.$2,
      _k = math.cos((points.isEmpty ? 0 : points.first.$1) * math.pi / 180) {
    for (final (lat, lon) in points) {
      final xy = _project(lat, lon);
      if (_xy.isNotEmpty) {
        final (px, py) = _xy.last;
        _cum.add(_cum.last + _hypot(xy.$1 - px, xy.$2 - py));
      } else {
        _cum.add(0);
      }
      _xy.add(xy);
    }
  }

  final double _lat0, _lon0, _k;
  final _xy = <(double, double)>[];
  final _cum = <double>[];
  static const _m = 111195.0; // metres per degree

  double get length => _cum.isEmpty ? 0 : _cum.last;

  (double, double) _project(double lat, double lon) =>
      ((lon - _lon0) * _k * _m, (lat - _lat0) * _m);

  static double _hypot(double x, double y) => math.sqrt(x * x + y * y);

  /// Distance off the route and distance along it of the closest point,
  /// looking only at the stretch between [from] and [to] metres along.
  (double, double) nearest(
    double lat,
    double lon, {
    double from = 0,
    double to = double.infinity,
  }) {
    if (_xy.isEmpty) return (double.infinity, 0);
    final (px, py) = _project(lat, lon);
    if (_xy.length == 1) return (_hypot(px - _xy[0].$1, py - _xy[0].$2), 0);
    var best = double.infinity;
    var along = 0.0;
    for (var i = 0; i < _xy.length - 1; i++) {
      final c0 = _cum[i], c1 = _cum[i + 1];
      if (c1 < from || c0 > to) continue;
      final (ax, ay) = _xy[i];
      final (bx, by) = _xy[i + 1];
      final dx = bx - ax, dy = by - ay;
      final len = c1 - c0;
      final len2 = dx * dx + dy * dy;
      var t = len2 == 0 ? 0.0 : ((px - ax) * dx + (py - ay) * dy) / len2;
      final tMin = len == 0 ? 0.0 : ((from - c0) / len).clamp(0.0, 1.0);
      final tMax = len == 0 ? 1.0 : ((to - c0) / len).clamp(0.0, 1.0);
      t = t.clamp(tMin, tMax);
      final d = _hypot(ax + t * dx - px, ay + t * dy - py);
      if (d < best) {
        best = d;
        along = c0 + t * len;
      }
    }
    return (best, along);
  }
}
