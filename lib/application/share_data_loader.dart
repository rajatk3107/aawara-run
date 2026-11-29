import '../data/repositories/activity_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../domain/engines/exercise_log.dart';
import '../domain/engines/route_privacy.dart';
import '../domain/models/gps_point.dart';
import '../domain/models/share_data.dart';
import '../domain/models/sport.dart';
import '../data/repositories/weather_repository.dart';

/// Gathers what the share cards need for one activity, or null if it
/// doesn't exist. The route respects the activity's hide distances.
Future<ShareData?> loadShareData(
  ActivityRepository activities,
  ProfileRepository profiles,
  String id, {
  bool useMiles = false,
  WeatherRepository? weather,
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
  final visible = visibleTrack(
    points,
    hideStartMeters: row.hideStartMeters,
    hideEndMeters: row.hideEndMeters,
  );
  final profile = await profiles.load();
  final exercises = ExerciseLog.parse(row.description);
  // Activities imported before strength totals were kept: work them out
  // from the exercise list in the description.
  final derived = ExerciseLog.totals(exercises);
  final conditions = await weather?.get(id);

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
    route: [for (final p in visible) (p.lat, p.lon)],
    track: visible,
    elevations: sampleElevations(visible),
    weather: conditions,
    avgHeartRate: row.avgHeartRate,
    weightKg: row.totalWeightKg ?? derived?.weightKg,
    sets: row.totalSets ?? derived?.sets,
    reps: row.totalReps ?? derived?.reps,
    exercises: exercises,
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

/// Up to [max] altitudes spread evenly along [track]; points without an
/// altitude are skipped. Empty when fewer than two altitudes exist.
List<double> sampleElevations(List<TrackPoint> track, {int max = 80}) {
  final alts = [
    for (final p in track)
      if (p.point.altitude != null) p.point.altitude!,
  ];
  if (alts.length < 2) return const [];
  if (alts.length <= max) return alts;
  return [
    for (var i = 0; i < max; i++)
      alts[(i * (alts.length - 1) / (max - 1)).round()],
  ];
}
