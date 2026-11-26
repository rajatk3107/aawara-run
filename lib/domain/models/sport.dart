/// Broad grouping used to order the sport picker.
enum SportCategory { foot, cycle, fitness, water, other }

/// Every activity type Aawara Run can record or log.
///
/// `id` is what gets persisted, so never rename an id once released.
enum SportType {
  run('run', 'Run', SportCategory.foot, recordsWithGps: true, countsTowardRunRecords: true),
  trailRun('trail_run', 'Trail Run', SportCategory.foot, recordsWithGps: true, countsTowardRunRecords: true),
  walk('walk', 'Walk', SportCategory.foot, recordsWithGps: true),
  hike('hike', 'Hike', SportCategory.foot, recordsWithGps: true),
  wheelchair('wheelchair', 'Wheelchair', SportCategory.foot, recordsWithGps: true),
  ride('ride', 'Ride', SportCategory.cycle, recordsWithGps: true, showsSpeed: true),
  mountainBikeRide('mountain_bike_ride', 'Mountain Bike Ride', SportCategory.cycle, recordsWithGps: true, showsSpeed: true),
  gravelRide('gravel_ride', 'Gravel Ride', SportCategory.cycle, recordsWithGps: true, showsSpeed: true),
  eBikeRide('e_bike_ride', 'E-Bike Ride', SportCategory.cycle, recordsWithGps: true, showsSpeed: true),
  workout('workout', 'Workout', SportCategory.fitness),
  weightTraining('weight_training', 'Weight Training', SportCategory.fitness),
  hiit('hiit', 'HIIT', SportCategory.fitness),
  yoga('yoga', 'Yoga', SportCategory.fitness),
  elliptical('elliptical', 'Elliptical', SportCategory.fitness),
  stairStepper('stair_stepper', 'Stair Stepper', SportCategory.fitness),
  swim('swim', 'Swim', SportCategory.water);

  const SportType(
    this.id,
    this.label,
    this.category, {
    this.recordsWithGps = false,
    this.countsTowardRunRecords = false,
    this.showsSpeed = false,
  });

  final String id;
  final String label;
  final SportCategory category;

  /// Can be recorded live with GPS (others are logged manually).
  final bool recordsWithGps;

  /// Efforts feed the running best-effort ladder (5K, 10K, …).
  final bool countsTowardRunRecords;

  /// Show km/h instead of min/km.
  final bool showsSpeed;

  static SportType fromId(String? id) {
    for (final s in values) {
      if (s.id == id) return s;
    }
    return SportType.run;
  }

  static List<SportType> get gpsTypes =>
      values.where((s) => s.recordsWithGps).toList(growable: false);
}
