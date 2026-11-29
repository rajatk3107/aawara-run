import '../engines/exercise_log.dart';
import '../engines/muscle_map.dart';
import '../engines/route_privacy.dart';
import 'gps_point.dart';
import 'sport.dart';
import 'weather.dart';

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
    this.track = const [],
    this.elevations = const [],
    this.weather,
    this.avgHeartRate,
    this.weightKg,
    this.sets,
    this.reps,
    this.exercises = const [],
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

  /// The visible part of the track with distance and moving time, for the
  /// replay. Trimmed like [route].
  final List<TrackPoint> track;

  /// Altitude samples along the visible track (≤ 80), for the profile.
  final List<double> elevations;

  /// Conditions at the start, when known.
  final Weather? weather;

  final int? avgHeartRate;

  /// Strength totals: weight lifted (kg), sets and reps; null unknown.
  final double? weightKg;
  final int? sets;
  final int? reps;

  /// Exercises read from the description (strength apps list them there).
  final List<Exercise> exercises;

  /// Muscles worked: from the exercises, else guessed from the name of a
  /// strength session.
  Map<Muscle, double> get workedMuscles {
    final fromLog = MuscleMap.of(exercises);
    if (fromLog.isNotEmpty) return fromLog;
    return sport.category == SportCategory.fitness
        ? MuscleMap.fromName(name)
        : const {};
  }

  bool get hasStrength =>
      (weightKg ?? 0) > 0 || (sets ?? 0) > 0 || (reps ?? 0) > 0;

  /// The same data with [pr] guaranteed in [prs] (replacing one with the
  /// same label), so a PR chosen elsewhere can always be shown.
  ShareData withPr(SharePr pr) => copyWith(
    prs: [
      for (final p in prs)
        if (p.label != pr.label) p,
      pr,
    ],
  );

  ShareData copyWith({
    List<SharePr>? prs,
    List<double>? elevations,
    List<RoutePoint>? route,
    List<TrackPoint>? track,
  }) => ShareData(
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
    route: route ?? this.route,
    splits: splits,
    prs: prs ?? this.prs,
    athleteName: athleteName,
    athletePhotoPath: athletePhotoPath,
    useMiles: useMiles,
    isManual: isManual,
    hasTrack: hasTrack,
    track: track ?? this.track,
    elevations: elevations ?? this.elevations,
    weather: weather,
    avgHeartRate: avgHeartRate,
    weightKg: weightKg,
    sets: sets,
    reps: reps,
    exercises: exercises,
  );
}
