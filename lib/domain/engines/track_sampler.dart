import 'dart:math' as math;

import '../../core/utils/geo.dart';
import '../models/activity_track.dart';
import '../models/gps_point.dart';

/// Thins a track for drawing: keeps the first point, every point at least
/// [minSpacingMeters] from the previously kept one, and always the last.
///
/// A 1 Hz track has thousands of points; drawing dozens of runs at once
/// only needs one every ~15 m to look identical on screen.
List<GpsPoint> downsampleTrack(
  List<GpsPoint> points, {
  double minSpacingMeters = 15,
}) {
  if (points.length <= 2) return List.of(points);
  final kept = <GpsPoint>[points.first];
  for (var i = 1; i < points.length - 1; i++) {
    final last = kept.last;
    final p = points[i];
    if (Geo.distance(last.lat, last.lon, p.lat, p.lon) >= minSpacingMeters) {
      kept.add(p);
    }
  }
  kept.add(points.last);
  return kept;
}

/// The id of the track passing closest to (lat, lon), if any is within
/// [maxMeters]. Used to open the run a user taps on the heatmap.
String? nearestTrackId(
  List<ActivityTrack> tracks,
  double lat,
  double lon, {
  double maxMeters = 30,
}) {
  String? bestId;
  var best = maxMeters;
  // Local planar projection around the tap; accurate to well under a metre
  // at the tens-of-metres scale that matters here.
  final mPerDegLat = Geo.earthRadiusMeters * math.pi / 180.0;
  final mPerDegLon = mPerDegLat * math.cos(lat * math.pi / 180.0);
  (double, double) local(GpsPoint p) =>
      ((p.lon - lon) * mPerDegLon, (p.lat - lat) * mPerDegLat);

  for (final t in tracks) {
    if (t.points.length < 2) continue;
    var prev = local(t.points.first);
    for (var i = 1; i < t.points.length; i++) {
      final cur = local(t.points[i]);
      final d = _distanceToSegment(prev, cur);
      if (d <= best) {
        best = d;
        bestId = t.activityId;
      }
      prev = cur;
    }
  }
  return bestId;
}

/// Distance from the origin to segment a–b in a local metric plane.
double _distanceToSegment((double, double) a, (double, double) b) {
  final (ax, ay) = a;
  final (bx, by) = b;
  final dx = bx - ax;
  final dy = by - ay;
  final len2 = dx * dx + dy * dy;
  var t = len2 == 0 ? 0.0 : -(ax * dx + ay * dy) / len2;
  t = t.clamp(0.0, 1.0);
  final px = ax + t * dx;
  final py = ay + t * dy;
  return math.sqrt(px * px + py * py);
}
