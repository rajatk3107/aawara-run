import '../data/repositories/activity_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../domain/engines/route_privacy.dart';
import '../domain/models/share_data.dart';
import '../domain/models/sport.dart';

/// Gathers what the share cards need for one activity, or null if it
/// doesn't exist. The route respects the activity's hide distances.
Future<ShareData?> loadShareData(
  ActivityRepository activities,
  ProfileRepository profiles,
  String id, {
  bool useMiles = false,
}) async {
  final row = await activities.activityById(id);
  if (row == null) return null;
  final points = row.isManual
      ? const <Never>[]
      : await activities.trackPointsFor(id);
  final splits = row.isManual
      ? const <Never>[]
      : await activities.splitsFor(id, unit: useMiles ? 'mi' : 'km');
  final efforts = await activities.bestEffortsFor(id);
  final profile = await profiles.load();

  return ShareData(
    activityId: id,
    name: row.name,
    sport: SportType.fromId(row.sportType),
    startedAt: row.startedAt,
    distanceMeters: row.distanceMeters,
    moving: Duration(milliseconds: row.movingMs),
    elevationGain: row.elevationGain,
    avgPaceSecondsPerKm: row.avgPaceSecondsPerKm,
    avgSpeedKmh: row.avgSpeedKmh,
    calories: row.calories,
    route: visibleRoute(
      points,
      hideStartMeters: row.hideStartMeters,
      hideEndMeters: row.hideEndMeters,
    ),
    splits: [
      for (final s in splits)
        if (!s.isPartial) s.duration,
    ],
    prs: [
      for (final e in efforts)
        if (e.isPersonalRecord) SharePr(label: e.label, seconds: e.seconds),
    ],
    athleteName: profile.displayName,
    athletePhotoPath: profile.photoPath,
    useMiles: useMiles,
    isManual: row.isManual,
    hasTrack: points.length >= 2,
  );
}
