import 'gps_point.dart';
import 'sport.dart';

/// A lightweight, downsampled route used for map overviews (the heatmap).
class ActivityTrack {
  const ActivityTrack({
    required this.activityId,
    required this.name,
    required this.sport,
    required this.startedAt,
    required this.points,
  });

  final String activityId;
  final String name;
  final SportType sport;
  final DateTime startedAt;
  final List<GpsPoint> points;
}
