import '../models/gps_point.dart';

/// A route position for drawing: (latitude, longitude).
typedef RoutePoint = (double, double);

/// The part of a track that may be shown publicly. Points within
/// [hideStartMeters] of the start or [hideEndMeters] of the finish are
/// dropped so a shared image never reveals where a run began or ended.
/// Returns an empty list when fewer than two points remain.
List<RoutePoint> visibleRoute(
  List<TrackPoint> track, {
  double hideStartMeters = 0,
  double hideEndMeters = 0,
}) =>
    [
      for (final p in visibleTrack(track,
          hideStartMeters: hideStartMeters, hideEndMeters: hideEndMeters))
        (p.point.lat, p.point.lon),
    ];

/// The track points behind [visibleRoute], with their distance and time,
/// for replays and profiles.
List<TrackPoint> visibleTrack(
  List<TrackPoint> track, {
  double hideStartMeters = 0,
  double hideEndMeters = 0,
}) {
  if (track.length < 2) return const [];
  final total = track.last.cumulativeMeters;
  final from = hideStartMeters < 0 ? 0.0 : hideStartMeters;
  final to = total - (hideEndMeters < 0 ? 0.0 : hideEndMeters);
  if (to <= from) return const [];
  final out = [
    for (final p in track)
      if (p.cumulativeMeters >= from && p.cumulativeMeters <= to) p,
  ];
  return out.length < 2 ? const [] : out;
}
