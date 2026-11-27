import 'dart:math' as math;

import '../../core/utils/geo.dart';
import '../models/gps_point.dart';
import 'track_sampler.dart';

/// Whether two routes start and end in the same places, in either
/// direction. A cheap first test before comparing whole tracks.
bool endpointsMatch(
  GpsPoint aStart,
  GpsPoint aEnd,
  GpsPoint bStart,
  GpsPoint bEnd, {
  double endpointMeters = 150,
}) {
  bool near(GpsPoint p, GpsPoint q) =>
      Geo.distance(p.lat, p.lon, q.lat, q.lon) <= endpointMeters;
  return (near(aStart, bStart) && near(aEnd, bEnd)) ||
      (near(aStart, bEnd) && near(aEnd, bStart));
}

/// Whether two tracks follow the same route, in either direction.
///
/// Both of these must hold:
/// - the starts and ends coincide within [endpointMeters] (or the start of
///   one meets the end of the other, for a route run in reverse), and the
///   lengths agree within [distanceTolerance];
/// - at least [coverage] of each track lies within [corridorMeters] of the
///   other. This is checked both ways, so a loop and an out-and-back along
///   one of its sides don't match even though they share a start.
bool isSameRoute(
  List<GpsPoint> a,
  List<GpsPoint> b, {
  double endpointMeters = 150,
  double distanceTolerance = 0.10,
  double corridorMeters = 60,
  double coverage = 0.8,
}) {
  if (a.length < 2 || b.length < 2) return false;
  if (!endpointsMatch(a.first, a.last, b.first, b.last,
      endpointMeters: endpointMeters)) {
    return false;
  }

  // Length is measured on a thinned track so GPS jitter can't inflate it.
  final la = _length(downsampleTrack(a, minSpacingMeters: 50));
  final lb = _length(downsampleTrack(b, minSpacingMeters: 50));
  final longer = math.max(la, lb);
  if (longer == 0 || (la - lb).abs() > distanceTolerance * longer) {
    return false;
  }

  final sa = downsampleTrack(a, minSpacingMeters: 25);
  final sb = downsampleTrack(b, minSpacingMeters: 25);
  return _covered(sa, sb, corridorMeters) >= coverage &&
      _covered(sb, sa, corridorMeters) >= coverage;
}

double _length(List<GpsPoint> pts) {
  var total = 0.0;
  for (var i = 1; i < pts.length; i++) {
    total += Geo.distance(pts[i - 1].lat, pts[i - 1].lon, pts[i].lat, pts[i].lon);
  }
  return total;
}

/// Fraction of [points] within [corridor] metres of the [track] polyline.
double _covered(List<GpsPoint> points, List<GpsPoint> track, double corridor) {
  if (points.isEmpty) return 0;
  var inside = 0;
  for (final p in points) {
    if (_distanceToPolyline(p, track) <= corridor) inside++;
  }
  return inside / points.length;
}

double _distanceToPolyline(GpsPoint p, List<GpsPoint> track) {
  final mPerDegLat = Geo.earthRadiusMeters * math.pi / 180.0;
  final mPerDegLon = mPerDegLat * math.cos(p.lat * math.pi / 180.0);
  (double, double) local(GpsPoint q) =>
      ((q.lon - p.lon) * mPerDegLon, (q.lat - p.lat) * mPerDegLat);

  var best = double.infinity;
  var prev = local(track.first);
  for (var i = 1; i < track.length; i++) {
    final cur = local(track[i]);
    final (ax, ay) = prev;
    final (bx, by) = cur;
    final dx = bx - ax, dy = by - ay;
    final len2 = dx * dx + dy * dy;
    final t = len2 == 0 ? 0.0 : (-(ax * dx + ay * dy) / len2).clamp(0.0, 1.0);
    final px = ax + t * dx, py = ay + t * dy;
    best = math.min(best, math.sqrt(px * px + py * py));
    prev = cur;
  }
  return best;
}
