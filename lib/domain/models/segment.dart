import '../engines/route_privacy.dart';

/// A stretch you time on every run that covers it.
class Segment {
  const Segment({
    required this.id,
    required this.name,
    required this.meters,
    required this.points,
    required this.createdAt,
  });

  final String id;
  final String name;
  final double meters;
  final List<RoutePoint> points;
  final DateTime createdAt;
}

/// One time on a segment, ranked among all times on it.
class SegmentEffort {
  const SegmentEffort({
    required this.segment,
    required this.activityId,
    required this.activityName,
    required this.start,
    required this.elapsed,
    required this.rank,
    required this.total,
  });

  final Segment segment;
  final String activityId;
  final String activityName;
  final DateTime start;
  final Duration elapsed;

  /// 1 is the fastest.
  final int rank;

  /// How many efforts the segment has.
  final int total;

  bool get isBest => rank == 1;
  double get paceSecondsPerKm => segment.meters > 0
      ? elapsed.inMilliseconds / 1000 / (segment.meters / 1000)
      : 0;
}
