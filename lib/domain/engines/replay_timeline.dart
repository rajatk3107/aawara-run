import '../models/gps_point.dart';

/// Where the replay is at one moment.
class ReplayFrame {
  const ReplayFrame({
    required this.index,
    required this.lat,
    required this.lon,
    required this.meters,
    required this.moving,
  });

  /// The last track point fully passed.
  final int index;
  final double lat;
  final double lon;
  final double meters;
  final Duration moving;

  /// Average pace so far; 0 before any distance or time.
  double get paceSecondsPerKm => meters > 0 && moving > Duration.zero
      ? moving.inMilliseconds / 1000 / (meters / 1000)
      : 0;
}

/// Turns a track into replay frames. Progress runs on moving time, so
/// pauses are skipped; a track with no moving time runs on distance.
class ReplayTimeline {
  ReplayTimeline(this.points)
    : _byTime = points.length >= 2 && points.last.moving > Duration.zero;

  final List<TrackPoint> points;
  final bool _byTime;

  bool get isEmpty => points.length < 2;
  double get totalMeters => isEmpty ? 0 : points.last.cumulativeMeters;
  Duration get totalMoving => isEmpty ? Duration.zero : points.last.moving;

  double _key(TrackPoint p) =>
      _byTime ? p.moving.inMilliseconds.toDouble() : p.cumulativeMeters;

  ReplayFrame _frameAt(int i) => ReplayFrame(
    index: i,
    lat: points[i].lat,
    lon: points[i].lon,
    meters: points[i].cumulativeMeters,
    moving: points[i].moving,
  );

  /// The frame at [progress] (0..1, clamped).
  ReplayFrame at(double progress) {
    if (points.isEmpty) {
      return const ReplayFrame(
        index: 0,
        lat: 0,
        lon: 0,
        meters: 0,
        moving: Duration.zero,
      );
    }
    if (isEmpty) return _frameAt(0);
    final p = progress.clamp(0.0, 1.0);
    final target =
        _key(points.first) + p * (_key(points.last) - _key(points.first));

    // First point at or past the target.
    var lo = 0, hi = points.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) ~/ 2;
      if (_key(points[mid]) >= target) {
        hi = mid;
      } else {
        lo = mid + 1;
      }
    }
    if (lo == 0) return _frameAt(0);
    final a = points[lo - 1], b = points[lo];
    final span = _key(b) - _key(a);
    final t = span <= 0 ? 1.0 : ((target - _key(a)) / span).clamp(0.0, 1.0);
    if (t >= 1) return _frameAt(lo);
    double lerp(double x, double y) => x + (y - x) * t;
    return ReplayFrame(
      index: lo - 1,
      lat: lerp(a.lat, b.lat),
      lon: lerp(a.lon, b.lon),
      meters: lerp(a.cumulativeMeters, b.cumulativeMeters),
      moving: Duration(
        milliseconds: lerp(
          a.moving.inMilliseconds.toDouble(),
          b.moving.inMilliseconds.toDouble(),
        ).round(),
      ),
    );
  }
}
