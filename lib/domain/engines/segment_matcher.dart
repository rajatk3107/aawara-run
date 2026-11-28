import 'dart:math' as math;

import '../../core/utils/geo.dart';
import '../models/gps_point.dart';
import 'route_privacy.dart';

/// One time a track covered a segment.
class SegmentPass {
  const SegmentPass({
    required this.startIndex,
    required this.endIndex,
    required this.start,
    required this.elapsed,
    required this.meters,
  });

  final int startIndex;
  final int endIndex;
  final DateTime start;

  /// Clock time from start to end; stopping inside the segment counts.
  final Duration elapsed;
  final double meters;
}

/// Finds where a track runs a segment, start to end in its direction.
abstract final class SegmentMatcher {
  /// How close to the segment's start and end a pass must come.
  static const endsRadius = 25.0;

  /// How far from the segment line a pass may stray.
  static const corridor = 30.0;

  /// Allowed difference between the distance covered and the segment's.
  static const lengthSlack = 0.10;

  static List<SegmentPass> match(
    List<RoutePoint> segment,
    double segmentMeters,
    List<TrackPoint> track,
  ) {
    if (segment.length < 2 || track.length < 2 || segmentMeters <= 0) {
      return const [];
    }
    final line = _Line(segment);
    final start = segment.first, end = segment.last;
    double toStart(TrackPoint p) =>
        Geo.distance(p.lat, p.lon, start.$1, start.$2);
    double toEnd(TrackPoint p) => Geo.distance(p.lat, p.lon, end.$1, end.$2);

    final passes = <SegmentPass>[];
    var i = 0;
    while (i < track.length) {
      if (toStart(track[i]) > endsRadius) {
        i++;
        continue;
      }
      // The closest point of this approach to the start.
      var best = i, k = i;
      while (k + 1 < track.length && toStart(track[k + 1]) <= endsRadius) {
        k++;
        if (toStart(track[k]) < toStart(track[best])) best = k;
      }
      final pass = _follow(track, best, segmentMeters, line, toEnd);
      if (pass != null) {
        passes.add(pass);
        // A loop's end is the next lap's start.
        i = math.max(pass.endIndex, best + 1);
      } else {
        i = k + 1;
      }
    }
    return passes;
  }

  static SegmentPass? _follow(
    List<TrackPoint> track,
    int from,
    double segmentMeters,
    _Line line,
    double Function(TrackPoint) toEnd,
  ) {
    final origin = track[from];
    int? end;
    for (var j = from + 1; j < track.length; j++) {
      final p = track[j];
      final covered = p.cumulativeMeters - origin.cumulativeMeters;
      if (covered > segmentMeters * (1 + lengthSlack)) break;
      if (line.distance(p.lat, p.lon) > corridor) break;
      if (covered >= segmentMeters * (1 - lengthSlack) &&
          toEnd(p) <= endsRadius) {
        if (end == null || toEnd(p) < toEnd(track[end])) {
          end = j;
        } else {
          break; // moving away from the end again
        }
      }
    }
    if (end == null) return null;
    final last = track[end];
    return SegmentPass(
      startIndex: from,
      endIndex: end,
      start: origin.timestamp,
      elapsed: last.timestamp.difference(origin.timestamp),
      meters: last.cumulativeMeters - origin.cumulativeMeters,
    );
  }

  /// The track thinned to a point about every [every] metres, both ends
  /// kept: what a segment stores.
  static List<RoutePoint> thin(List<TrackPoint> track, {double every = 10}) {
    if (track.isEmpty) return const [];
    final out = <RoutePoint>[(track.first.lat, track.first.lon)];
    var last = track.first.cumulativeMeters;
    for (final p in track.skip(1)) {
      if (p.cumulativeMeters - last >= every) {
        out.add((p.lat, p.lon));
        last = p.cumulativeMeters;
      }
    }
    final tail = (track.last.lat, track.last.lon);
    if (out.last != tail) out.add(tail);
    return out;
  }
}

/// A polyline in local metres, for point-to-line distances.
class _Line {
  _Line(List<RoutePoint> pts)
    : _lat0 = pts.first.$1,
      _lon0 = pts.first.$2,
      _k = math.cos(pts.first.$1 * math.pi / 180) {
    for (final (lat, lon) in pts) {
      _xy.add(_project(lat, lon));
    }
  }

  final double _lat0, _lon0, _k;
  final _xy = <(double, double)>[];
  static const _m = 111195.0; // metres per degree

  (double, double) _project(double lat, double lon) =>
      ((lon - _lon0) * _k * _m, (lat - _lat0) * _m);

  double distance(double lat, double lon) {
    final (px, py) = _project(lat, lon);
    var best = double.infinity;
    for (var i = 0; i < _xy.length - 1; i++) {
      final (ax, ay) = _xy[i];
      final (bx, by) = _xy[i + 1];
      final dx = bx - ax, dy = by - ay;
      final len2 = dx * dx + dy * dy;
      var t = len2 == 0 ? 0.0 : ((px - ax) * dx + (py - ay) * dy) / len2;
      t = t.clamp(0.0, 1.0);
      final cx = ax + t * dx - px, cy = ay + t * dy - py;
      final d = math.sqrt(cx * cx + cy * cy);
      if (d < best) best = d;
    }
    return best;
  }
}
