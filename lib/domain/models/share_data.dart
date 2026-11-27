import '../engines/route_privacy.dart';
import 'sport.dart';

/// A personal record achieved in the shared activity.
class SharePr {
  const SharePr({required this.label, required this.seconds});

  final String label;
  final int seconds;
}

/// Everything a share card can show about one activity. The route is
/// already trimmed by the activity's hide distances.
class ShareData {
  const ShareData({
    required this.activityId,
    required this.name,
    required this.sport,
    required this.startedAt,
    required this.distanceMeters,
    required this.moving,
    required this.elevationGain,
    required this.avgPaceSecondsPerKm,
    required this.avgSpeedKmh,
    required this.calories,
    this.route = const [],
    this.splits = const [],
    this.prs = const [],
    this.athleteName,
    this.athletePhotoPath,
    this.useMiles = false,
    this.isManual = false,
    this.hasTrack = false,
  });

  final String activityId;
  final String name;
  final SportType sport;
  final DateTime startedAt;
  final double distanceMeters;
  final Duration moving;
  final double elevationGain;
  final double avgPaceSecondsPerKm;
  final double avgSpeedKmh;
  final int calories;
  final List<RoutePoint> route;

  /// Full km (or mile) splits only; a partial last split is left out.
  final List<Duration> splits;
  final List<SharePr> prs;
  final String? athleteName;
  final String? athletePhotoPath;
  final bool useMiles;
  final bool isManual;

  /// Whether a recorded GPS track exists (for GPX), even when the hide
  /// distances leave no visible [route].
  final bool hasTrack;

  /// The same data with [pr] guaranteed in [prs] (replacing one with the
  /// same label), so a PR chosen elsewhere can always be shown.
  ShareData withPr(SharePr pr) => ShareData(
        activityId: activityId,
        name: name,
        sport: sport,
        startedAt: startedAt,
        distanceMeters: distanceMeters,
        moving: moving,
        elevationGain: elevationGain,
        avgPaceSecondsPerKm: avgPaceSecondsPerKm,
        avgSpeedKmh: avgSpeedKmh,
        calories: calories,
        route: route,
        splits: splits,
        prs: [for (final p in prs) if (p.label != pr.label) p, pr],
        athleteName: athleteName,
        athletePhotoPath: athletePhotoPath,
        useMiles: useMiles,
        isManual: isManual,
        hasTrack: hasTrack,
      );
}
