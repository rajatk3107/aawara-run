import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'tables.dart';
part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Activities,
    GpsPoints,
    Splits,
    Laps,
    Loops,
    Milestones,
    PersonalRecords,
    PersonalRecordHistory,
    BestEfforts,
    UserSettings,
    Gear,
    ActivityPhotos,
    Segments,
    SegmentEfforts,
    Routes,
    ActivityWeather,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  /// Opens a database file directly, e.g. a backup copy being restored.
  AppDatabase.file(File file) : super(NativeDatabase(file));

  @override
  int get schemaVersion => 11;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_gps_activity '
        'ON gps_points(activity_id, sequence)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_splits_activity '
        'ON splits(activity_id, unit, "index")',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_loops_activity '
        'ON loops(activity_id, "index")',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_activities_started '
        'ON activities(started_at DESC)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_pr_distance '
        'ON personal_records(distance_meters)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_best_efforts_activity '
        'ON best_efforts(activity_id)',
      );
      await customStatement(_photosIndex);
      await customStatement(_externalIndex);
      await customStatement(_segmentEffortsIndex);
      await customStatement(_activityEffortsIndex);
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // v2 added richer activity stats and per-activity best efforts.
        await m.addColumn(activities, activities.maxElevation);
        await m.addColumn(activities, activities.minElevation);
        await m.addColumn(activities, activities.maxSpeedKmh);
        await m.addColumn(activities, activities.fastestSplitSecondsPerKm);
        await m.createTable(bestEfforts);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_best_efforts_activity '
          'ON best_efforts(activity_id)',
        );
      }
      if (from < 3) {
        // v3 added activity details (sport, notes, effort, shoe,
        // share-privacy trim) and the gear table.
        await m.addColumn(activities, activities.sportType);
        await m.addColumn(activities, activities.description);
        await m.addColumn(activities, activities.privateNotes);
        await m.addColumn(activities, activities.tag);
        await m.addColumn(activities, activities.perceivedEffort);
        await m.addColumn(activities, activities.gearId);
        await m.addColumn(activities, activities.isManual);
        await m.addColumn(activities, activities.hideStartMeters);
        await m.addColumn(activities, activities.hideEndMeters);
        await m.createTable(gear);
      }
      if (from < 4) {
        // v4 added photos on activities.
        await m.createTable(activityPhotos);
        await customStatement(_photosIndex);
      }
      if (from < 5) {
        // v5 records where an activity came from, for imports.
        await m.addColumn(activities, activities.source);
        await m.addColumn(activities, activities.externalId);
        await customStatement(_externalIndex);
      }
      if (from < 6) {
        // v6 labels laps with their workout step and pace target.
        await m.addColumn(laps, laps.label);
        await m.addColumn(laps, laps.kind);
        await m.addColumn(laps, laps.targetFast);
        await m.addColumn(laps, laps.targetSlow);
      }
      if (from < 7) {
        // v7 added personal segments.
        await m.createTable(segments);
        await m.createTable(segmentEfforts);
        await customStatement(_segmentEffortsIndex);
        await customStatement(_activityEffortsIndex);
      }
      if (from < 8) {
        // v8 keeps heart rate on points and its summary on activities.
        await m.addColumn(gpsPoints, gpsPoints.heartRate);
        await m.addColumn(activities, activities.avgHeartRate);
        await m.addColumn(activities, activities.maxHeartRate);
      }
      if (from < 9) {
        // v9 added saved routes.
        await m.createTable(routes);
      }
      if (from < 10) {
        // v10 keeps the weather at the start of activities.
        await m.createTable(activityWeather);
      }
      if (from < 11) {
        // v11 keeps strength totals (weight lifted, sets, reps).
        await m.addColumn(activities, activities.totalWeightKg);
        await m.addColumn(activities, activities.totalSets);
        await m.addColumn(activities, activities.totalReps);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

const _photosIndex =
    'CREATE INDEX IF NOT EXISTS idx_photos_activity '
    'ON activity_photos(activity_id, sort_order)';

const _externalIndex =
    'CREATE INDEX IF NOT EXISTS idx_activities_external '
    'ON activities(external_id)';

const _segmentEffortsIndex =
    'CREATE INDEX IF NOT EXISTS idx_segment_efforts_segment '
    'ON segment_efforts(segment_id, elapsed_ms)';

const _activityEffortsIndex =
    'CREATE INDEX IF NOT EXISTS idx_segment_efforts_activity '
    'ON segment_efforts(activity_id)';

QueryExecutor _openConnection() {
  return driftDatabase(
    name: 'aawara_run',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
