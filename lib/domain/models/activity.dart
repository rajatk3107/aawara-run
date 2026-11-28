import 'gps_point.dart';
import 'sport.dart';

/// Quality grade for a segment, derived from GPS accuracy and point density.
enum GpsQuality { good, fair, poor }

extension GpsQualityX on GpsQuality {
  String get label => switch (this) {
    GpsQuality.good => 'GOOD',
    GpsQuality.fair => 'FAIR',
    GpsQuality.poor => 'POOR',
  };
}

/// A fixed-distance split (every 1 km or every 1 mile).
class RunSplit {
  const RunSplit({
    required this.index,
    required this.unit,
    required this.startMeters,
    required this.endMeters,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.elevationGain,
    required this.quality,
    required this.isPartial,
  });

  final int index;

  /// `km` or `mi`.
  final String unit;
  final double startMeters;
  final double endMeters;
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;
  final double elevationGain;
  final GpsQuality quality;

  /// True for the trailing incomplete split.
  final bool isPartial;

  double get distanceMeters => endMeters - startMeters;

  /// Seconds per kilometre.
  double get paceSecondsPerKm {
    if (distanceMeters <= 0 || duration.inMilliseconds <= 0) return 0;
    return (duration.inMilliseconds / 1000.0) / (distanceMeters / 1000.0);
  }

  double get speedKmh {
    if (duration.inSeconds <= 0) return 0;
    return (distanceMeters / 1000.0) / (duration.inSeconds / 3600.0);
  }
}

/// A milestone crossing detected during a run.
class Milestone {
  const Milestone({
    required this.meters,
    required this.label,
    required this.crossedAt,
    required this.elapsed,
    required this.moving,
    required this.paceSecondsPerKm,
    required this.speedKmh,
    this.previousBestSeconds,
    this.isPersonalRecord = false,
  });

  final double meters;
  final String label;
  final DateTime crossedAt;
  final Duration elapsed;
  final Duration moving;
  final double paceSecondsPerKm;
  final double speedKmh;

  /// Best prior time for this distance, if any.
  final int? previousBestSeconds;
  final bool isPersonalRecord;

  /// Positive = slower than the previous best.
  int? get deltaSeconds {
    final prev = previousBestSeconds;
    if (prev == null) return null;
    return moving.inSeconds - prev;
  }
}

/// A manual lap.
class Lap {
  const Lap({
    required this.index,
    required this.startTime,
    required this.endTime,
    required this.startMeters,
    required this.endMeters,
    required this.startLat,
    required this.startLon,
    required this.endLat,
    required this.endLon,
    required this.duration,
    required this.elevationGain,
    this.label,
    this.kind,
    this.targetFast,
    this.targetSlow,
  });

  final int index;
  final DateTime startTime;
  final DateTime endTime;
  final double startMeters;
  final double endMeters;
  final double startLat;
  final double startLon;
  final double endLat;
  final double endLon;
  final Duration duration;
  final double elevationGain;

  /// Workout step this lap was, e.g. "Rep 3 of 6 · 400 m"; null for a
  /// lap pressed by hand.
  final String? label;

  /// `warmup`, `work`, `recover` or `cooldown` for workout laps.
  final String? kind;

  /// The step's pace target (seconds per km), when it had one.
  final double? targetFast;
  final double? targetSlow;

  double get distanceMeters => endMeters - startMeters;

  double get paceSecondsPerKm {
    if (distanceMeters <= 0 || duration.inMilliseconds <= 0) return 0;
    return (duration.inMilliseconds / 1000.0) / (distanceMeters / 1000.0);
  }

  double get speedKmh {
    if (duration.inSeconds <= 0) return 0;
    return (distanceMeters / 1000.0) / (duration.inSeconds / 3600.0);
  }
}

/// An automatically detected (or manually recorded) loop.
class Loop {
  const Loop({
    required this.index,
    required this.startTime,
    required this.endTime,
    required this.startMeters,
    required this.endMeters,
    required this.duration,
    required this.elevationGain,
    required this.startLat,
    required this.startLon,
    this.autoDetected = true,
  });

  final int index;
  final DateTime startTime;
  final DateTime endTime;
  final double startMeters;
  final double endMeters;
  final Duration duration;
  final double elevationGain;
  final double startLat;
  final double startLon;
  final bool autoDetected;

  double get distanceMeters => endMeters - startMeters;

  double get paceSecondsPerKm {
    if (distanceMeters <= 0 || duration.inMilliseconds <= 0) return 0;
    return (duration.inMilliseconds / 1000.0) / (distanceMeters / 1000.0);
  }

  double get speedKmh {
    if (duration.inSeconds <= 0) return 0;
    return (distanceMeters / 1000.0) / (duration.inSeconds / 3600.0);
  }
}

/// A rolling-distance personal record.
class PersonalRecord {
  const PersonalRecord({
    required this.distanceMeters,
    required this.label,
    required this.bestSeconds,
    required this.achievedAt,
    required this.activityId,
    this.previousBestSeconds,
    this.previousAchievedAt,
    this.startMetersInActivity = 0,
  });

  final double distanceMeters;
  final String label;
  final int bestSeconds;
  final DateTime achievedAt;
  final String activityId;
  final int? previousBestSeconds;
  final DateTime? previousAchievedAt;

  /// Where inside the source activity the effort began.
  final double startMetersInActivity;

  double get paceSecondsPerKm => bestSeconds / (distanceMeters / 1000.0);

  int? get improvementSeconds {
    final prev = previousBestSeconds;
    if (prev == null) return null;
    return prev - bestSeconds;
  }

  bool get isImprovement {
    final prev = previousBestSeconds;
    return prev != null && bestSeconds < prev;
  }
}

/// A best effort achieved in an activity, with its all-time rank.
///
/// Strava surfaces these as "Best Efforts" with a rank badge: a 5K that is the
/// fastest ever shows a gold PR trophy, the second fastest a silver "2".
class BestEffort {
  const BestEffort({
    required this.distanceMeters,
    required this.label,
    required this.seconds,
    required this.rank,
    this.previousBestSeconds,
  });

  final double distanceMeters;
  final String label;
  final int seconds;

  /// 1 = all-time best, 2 = second best, null = not in the top ranks.
  final int? rank;

  final int? previousBestSeconds;

  double get paceSecondsPerKm => seconds / (distanceMeters / 1000.0);

  bool get isPersonalRecord => rank == 1;

  /// Seconds faster than the previous best, when this is a new record.
  int? get improvementSeconds {
    final prev = previousBestSeconds;
    if (prev == null || rank != 1) return null;
    return prev - seconds;
  }

  /// Strava-style caption under the effort.
  String get caption {
    if (rank == 1) return 'New best of all-time!';
    if (rank == 2) return 'New 2nd best of all-time!';
    if (rank == 3) return 'New 3rd best of all-time!';
    return '';
  }
}

/// A live comparison of the current rolling effort against the stored PR.
class LivePrComparison {
  const LivePrComparison({
    required this.distanceMeters,
    required this.label,
    required this.currentSeconds,
    required this.prSeconds,
    required this.deltaSeconds,
    required this.progress,
  });

  final double distanceMeters;
  final String label;

  /// Elapsed time of the in-progress effort.
  final int currentSeconds;
  final int prSeconds;

  /// Negative = ahead of PR pace.
  final int deltaSeconds;

  /// 0..1 completion of the effort window.
  final double progress;

  bool get isAhead => deltaSeconds < 0;
}

/// Aggregate statistics for a completed activity.
class ActivitySummary {
  const ActivitySummary({
    required this.distanceMeters,
    required this.elapsed,
    required this.moving,
    required this.elevationGain,
    required this.avgPaceSecondsPerKm,
    required this.bestPaceSecondsPerKm,
    required this.avgSpeedKmh,
    required this.calories,
    required this.loopCount,
    required this.milestoneCount,
    required this.newPrCount,
    required this.pointCount,
    required this.avgAccuracy,
    this.maxElevation = 0,
    this.minElevation = 0,
    this.maxSpeedKmh = 0,
    this.fastestSplitSecondsPerKm = 0,
  });

  final double distanceMeters;
  final Duration elapsed;
  final Duration moving;
  final double elevationGain;
  final double avgPaceSecondsPerKm;
  final double bestPaceSecondsPerKm;
  final double avgSpeedKmh;
  final int calories;
  final int loopCount;
  final int milestoneCount;
  final int newPrCount;
  final int pointCount;
  final double avgAccuracy;

  /// Highest and lowest recorded altitude, in metres.
  final double maxElevation;
  final double minElevation;

  /// Peak instantaneous speed, in km/h.
  final double maxSpeedKmh;

  /// Fastest complete split, in seconds per kilometre.
  final double fastestSplitSecondsPerKm;

  /// Pace including stopped time — Strava's "Avg Elapsed Pace".
  double get avgElapsedPaceSecondsPerKm {
    if (distanceMeters < 10 || elapsed.inMilliseconds <= 0) return 0;
    return (elapsed.inMilliseconds / 1000.0) / (distanceMeters / 1000.0);
  }

  static ActivitySummary empty() => const ActivitySummary(
    distanceMeters: 0,
    elapsed: Duration.zero,
    moving: Duration.zero,
    elevationGain: 0,
    avgPaceSecondsPerKm: 0,
    bestPaceSecondsPerKm: 0,
    avgSpeedKmh: 0,
    calories: 0,
    loopCount: 0,
    milestoneCount: 0,
    newPrCount: 0,
    pointCount: 0,
    avgAccuracy: 0,
  );
}

/// Snapshot of the live tracking state consumed by the UI.
class LiveStats {
  const LiveStats({
    required this.distanceMeters,
    required this.elapsed,
    required this.moving,
    required this.currentPaceSecondsPerKm,
    required this.avgPaceSecondsPerKm,
    required this.currentSpeedKmh,
    required this.elevationGain,
    required this.accuracy,
    required this.quality,
    required this.pointCount,
    required this.isPaused,
    required this.isRecording,
    required this.currentSplitMeters,
    required this.nextMilestoneMeters,
    required this.nextMilestoneLabel,
    required this.loopCount,
    required this.lapCount,
    required this.track,
    this.isAutoPaused = false,
    this.sport = SportType.run,
    this.workout,
    this.heartRate,
    this.route,
  });

  final double distanceMeters;
  final Duration elapsed;
  final Duration moving;
  final double currentPaceSecondsPerKm;
  final double avgPaceSecondsPerKm;
  final double currentSpeedKmh;
  final double elevationGain;
  final double accuracy;
  final GpsQuality quality;
  final int pointCount;
  final bool isPaused;
  final bool isRecording;
  final double currentSplitMeters;
  final double nextMilestoneMeters;
  final String nextMilestoneLabel;
  final int loopCount;
  final int lapCount;
  final List<TrackPoint> track;

  /// Paused by auto-pause (implies [isPaused]).
  final bool isAutoPaused;

  /// Where the running workout is; null without one.
  final WorkoutStatus? workout;

  /// Live beats per minute from a paired sensor; null without a signal.
  final int? heartRate;

  /// The route being followed; null without one.
  final RouteStatus? route;

  /// The sport being recorded; ride-type sports show speed.
  final SportType sport;

  static LiveStats idle() => const LiveStats(
    distanceMeters: 0,
    elapsed: Duration.zero,
    moving: Duration.zero,
    currentPaceSecondsPerKm: 0,
    avgPaceSecondsPerKm: 0,
    currentSpeedKmh: 0,
    elevationGain: 0,
    accuracy: 0,
    quality: GpsQuality.poor,
    pointCount: 0,
    isPaused: false,
    isRecording: false,
    currentSplitMeters: 0,
    nextMilestoneMeters: 1000,
    nextMilestoneLabel: '1K',
    loopCount: 0,
    lapCount: 0,
    track: [],
  );
}

/// The live state of a structured workout, for the Record screen.
class WorkoutStatus {
  const WorkoutStatus({
    required this.name,
    required this.label,
    required this.kind,
    required this.amount,
    required this.remainingMeters,
    required this.remainingTime,
    required this.isDistance,
    required this.progress,
    required this.step,
    required this.steps,
    this.target,
    this.done = false,
  });

  final String name;

  /// "Warm-up", "Rep 3 of 6", "Recover", "Cool-down".
  final String label;
  final String kind;

  /// "400 m", "10 min".
  final String amount;
  final double remainingMeters;
  final Duration remainingTime;
  final bool isDistance;
  final double progress;

  /// 1-based step number and the total.
  final int step;
  final int steps;
  final (double, double)? target;
  final bool done;
}

/// Where you are on the route you're following, for the Record screen.
class RouteStatus {
  const RouteStatus({
    required this.name,
    required this.remaining,
    required this.offRoute,
    required this.offBy,
    required this.started,
    required this.finished,
    required this.points,
  });

  final String name;

  /// Metres left along the route.
  final double remaining;
  final bool offRoute;

  /// Metres from the nearest part of the route.
  final double offBy;

  /// False until you first reach the route.
  final bool started;
  final bool finished;

  /// The route as (lat, lon), to draw under the live track.
  final List<(double, double)> points;
}
