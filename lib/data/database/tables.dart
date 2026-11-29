part of 'app_database.dart';

/// Activities — one row per recorded run.
@DataClassName('ActivityRow')
class Activities extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withDefault(const Constant('Run'))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  /// Total distance in metres.
  RealColumn get distanceMeters => real().withDefault(const Constant(0))();

  /// Wall-clock duration including pauses, in milliseconds.
  IntColumn get elapsedMs => integer().withDefault(const Constant(0))();

  /// Duration excluding pauses, in milliseconds.
  IntColumn get movingMs => integer().withDefault(const Constant(0))();

  RealColumn get elevationGain => real().withDefault(const Constant(0))();
  RealColumn get avgPaceSecondsPerKm => real().withDefault(const Constant(0))();
  RealColumn get bestPaceSecondsPerKm =>
      real().withDefault(const Constant(0))();
  RealColumn get avgSpeedKmh => real().withDefault(const Constant(0))();
  IntColumn get calories => integer().withDefault(const Constant(0))();
  IntColumn get loopCount => integer().withDefault(const Constant(0))();
  IntColumn get milestoneCount => integer().withDefault(const Constant(0))();
  IntColumn get newPrCount => integer().withDefault(const Constant(0))();
  IntColumn get pointCount => integer().withDefault(const Constant(0))();
  RealColumn get avgAccuracy => real().withDefault(const Constant(0))();

  /// Highest and lowest recorded altitude, in metres.
  RealColumn get maxElevation => real().withDefault(const Constant(0))();
  RealColumn get minElevation => real().withDefault(const Constant(0))();

  /// Peak instantaneous speed, in km/h.
  RealColumn get maxSpeedKmh => real().withDefault(const Constant(0))();

  /// Fastest complete split, in seconds per kilometre.
  RealColumn get fastestSplitSecondsPerKm =>
      real().withDefault(const Constant(0))();

  /// `completed`, `active`, or `recovered`.
  TextColumn get status => text().withDefault(const Constant('completed'))();

  /// JSON-encoded summary of the route bounds for fast list rendering.
  TextColumn get boundsJson => text().nullable()();

  // ── v3: activity details ────────────────────────────────────────────

  /// `SportType.id`, e.g. `run`, `trail_run`, `ride`.
  TextColumn get sportType => text().withDefault(const Constant('run'))();
  TextColumn get description => text().nullable()();

  /// Visible only to the owner; never rendered on share cards.
  TextColumn get privateNotes => text().nullable()();

  /// `ActivityTag.id`, e.g. `race`, `long_run`.
  TextColumn get tag => text().nullable()();

  /// Perceived effort, 1 (very easy) … 10 (max).
  IntColumn get perceivedEffort => integer().nullable()();

  /// Shoe (gear) used. Cleared when the shoe is deleted.
  TextColumn get gearId => text().nullable()();

  /// Entered by hand rather than recorded with GPS.
  BoolColumn get isManual => boolean().withDefault(const Constant(false))();

  /// Metres trimmed from the start/end of the route on share images.
  RealColumn get hideStartMeters => real().withDefault(const Constant(0))();
  RealColumn get hideEndMeters => real().withDefault(const Constant(0))();

  /// Where the activity came from: 'recorded' (this app) or 'imported'.
  TextColumn get source => text().withDefault(const Constant('recorded'))();

  /// The id in the file or archive it was imported from, e.g.
  /// `strava:1234`, so importing again skips it.
  TextColumn get externalId => text().nullable()();

  /// Average and highest heart rate (v8); null without heart rate.
  IntColumn get avgHeartRate => integer().nullable()();
  IntColumn get maxHeartRate => integer().nullable()();

  /// Strength totals (v11), e.g. from a Hevy workout synced to Strava;
  /// null when not a strength session or not reported.
  RealColumn get totalWeightKg => real().nullable()();
  IntColumn get totalSets => integer().nullable()();
  IntColumn get totalReps => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Shoes (and later other gear). Distance is derived from activities.
@DataClassName('GearRow')
class Gear extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text().withDefault(const Constant('shoe'))();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  TextColumn get model => text().nullable()();

  /// Distance already on the shoe before it was added to the app.
  RealColumn get startingMeters => real().withDefault(const Constant(0))();

  /// Distance at which to suggest replacing it (default 700 km).
  RealColumn get alertMeters => real().withDefault(const Constant(700000))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get retiredAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Raw GPS points. Never mutated after insert; analytics are reproducible.
@DataClassName('GpsPointRow')
class GpsPoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get activityId => text().customConstraint(
    'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  )();
  IntColumn get sequence => integer()();
  RealColumn get lat => real()();
  RealColumn get lon => real()();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get altitude => real().nullable()();
  RealColumn get accuracy => real().nullable()();
  RealColumn get speed => real().nullable()();
  RealColumn get bearing => real().nullable()();

  /// Cumulative distance at this point, in metres.
  RealColumn get cumulativeMeters => real().withDefault(const Constant(0))();

  /// Moving time at this point, in milliseconds.
  IntColumn get movingMs => integer().withDefault(const Constant(0))();

  /// True when the point was recorded while paused (position only).
  BoolColumn get isPaused => boolean().withDefault(const Constant(false))();

  /// Beats per minute at this point (v8), from a sensor or imported file.
  IntColumn get heartRate => integer().nullable()();
}

/// Fixed-distance splits (km and mile).
@DataClassName('SplitRow')
class Splits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get activityId => text().customConstraint(
    'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  )();
  IntColumn get index => integer()();

  /// `km` or `mi`.
  TextColumn get unit => text()();
  RealColumn get startMeters => real()();
  RealColumn get endMeters => real()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  IntColumn get durationMs => integer()();
  RealColumn get elevationGain => real().withDefault(const Constant(0))();
  TextColumn get quality => text().withDefault(const Constant('fair'))();
  BoolColumn get isPartial => boolean().withDefault(const Constant(false))();
}

/// Manual laps.
@DataClassName('LapRow')
class Laps extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get activityId => text().customConstraint(
    'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  )();
  IntColumn get index => integer()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  RealColumn get startMeters => real()();
  RealColumn get endMeters => real()();
  RealColumn get startLat => real()();
  RealColumn get startLon => real()();
  RealColumn get endLat => real()();
  RealColumn get endLon => real()();
  IntColumn get durationMs => integer()();
  RealColumn get elevationGain => real().withDefault(const Constant(0))();

  /// Workout step this lap was (v6), e.g. "Rep 3 of 6 · 400 m".
  TextColumn get label => text().nullable()();
  TextColumn get kind => text().nullable()();
  RealColumn get targetFast => real().nullable()();
  RealColumn get targetSlow => real().nullable()();
}

/// Automatically detected and manually recorded loops.
@DataClassName('LoopRow')
class Loops extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get activityId => text().customConstraint(
    'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  )();
  IntColumn get index => integer()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  RealColumn get startMeters => real()();
  RealColumn get endMeters => real()();
  RealColumn get startLat => real()();
  RealColumn get startLon => real()();
  IntColumn get durationMs => integer()();
  RealColumn get elevationGain => real().withDefault(const Constant(0))();
  BoolColumn get autoDetected => boolean().withDefault(const Constant(true))();
}

/// Milestone crossings.
@DataClassName('MilestoneRow')
class Milestones extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get activityId => text().customConstraint(
    'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  )();
  RealColumn get meters => real()();
  TextColumn get label => text()();
  DateTimeColumn get crossedAt => dateTime()();
  IntColumn get movingMs => integer()();
  RealColumn get paceSecondsPerKm => real()();
  RealColumn get speedKmh => real()();
  IntColumn get previousBestSeconds => integer().nullable()();
  BoolColumn get isPersonalRecord =>
      boolean().withDefault(const Constant(false))();
}

/// Best efforts achieved in a specific activity, with their all-time rank.
///
/// Distinct from `personal_records`, which holds only the current best per
/// distance. This table records what each activity achieved, so the detail
/// screen can show "5K — 35:50 — New best of all-time!".
@DataClassName('BestEffortRow')
class BestEfforts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get activityId => text().customConstraint(
    'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  )();
  RealColumn get distanceMeters => real()();
  TextColumn get label => text()();
  IntColumn get seconds => integer()();

  /// 1 = all-time best, 2 = second best, null = outside the top ranks.
  IntColumn get rank => integer().nullable()();
  IntColumn get previousBestSeconds => integer().nullable()();
}

/// Current personal records, one row per distance.
@DataClassName('PersonalRecordRow')
class PersonalRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get distanceMeters => real()();
  TextColumn get label => text()();
  IntColumn get bestSeconds => integer()();
  DateTimeColumn get achievedAt => dateTime()();
  TextColumn get activityId => text()();
  IntColumn get previousBestSeconds => integer().nullable()();
  DateTimeColumn get previousAchievedAt => dateTime().nullable()();
  RealColumn get startMetersInActivity =>
      real().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {distanceMeters},
  ];
}

/// Append-only history of PR changes.
@DataClassName('PersonalRecordHistoryRow')
class PersonalRecordHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get distanceMeters => real()();
  TextColumn get label => text()();
  IntColumn get bestSeconds => integer()();
  IntColumn get previousBestSeconds => integer().nullable()();
  DateTimeColumn get achievedAt => dateTime()();
  TextColumn get activityId => text()();
  IntColumn get improvementSeconds => integer().nullable()();
}

/// Key/value user settings.
@DataClassName('UserSettingRow')
class UserSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Photos attached to an activity. [path] is relative to the app's
/// documents dir so a backup restores on any install.
@DataClassName('ActivityPhotoRow')
class ActivityPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get activityId => text().customConstraint(
    'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  )();
  TextColumn get path => text()();
  DateTimeColumn get addedAt => dateTime()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A stretch of road or trail you want to time on every run (v7).
@DataClassName('SegmentRow')
class Segments extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get distanceMeters => real()();

  /// `[[lat, lon], …]`, a point about every 10 m.
  TextColumn get pointsJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One time an activity covered a segment (v7).
@DataClassName('SegmentEffortRecord')
class SegmentEfforts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get segmentId => text().customConstraint(
    'NOT NULL REFERENCES segments(id) ON DELETE CASCADE',
  )();
  TextColumn get activityId => text().customConstraint(
    'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  )();
  DateTimeColumn get startTime => dateTime()();
  IntColumn get elapsedMs => integer()();
  RealColumn get startMeters => real()();
  RealColumn get endMeters => real()();
}

/// A saved route to follow: drawn on the map or taken from an activity
/// (v9). Not tied to the activity, so deleting it keeps the route.
@DataClassName('RouteRow')
class Routes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get distanceMeters => real()();

  /// Total climb in metres; null when unknown (drawn offline).
  RealColumn get elevationGain => real().nullable()();

  /// `[[lat, lon], …]`, a point about every 10 m.
  TextColumn get pointsJson => text()();

  /// Height per point, when known (routes from activities).
  TextColumn get elevationsJson => text().nullable()();
  TextColumn get sourceActivityId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Weather at the start of an activity (v10). Rows exist only when known.
@DataClassName('WeatherRow')
class ActivityWeather extends Table {
  TextColumn get activityId => text().customConstraint(
    'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  )();
  RealColumn get temperature => real()();
  RealColumn get feelsLike => real()();
  RealColumn get humidity => real()();
  RealColumn get windKmh => real()();
  IntColumn get code => integer()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {activityId};
}
