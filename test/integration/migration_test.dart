import 'package:aawara_run/data/database/app_database.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../generated_migrations/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('v2 to v3 keeps existing activities and fills new defaults', () async {
    final schema = await verifier.schemaAt(2);
    schema.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at, distance_meters) "
      "VALUES ('a1', 'Morning Run', 1767254400, 5030.0)",
    );

    final db = AppDatabase.forTesting(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    final row = await (db.select(
      db.activities,
    )..where((a) => a.id.equals('a1'))).getSingle();
    expect(row.name, 'Morning Run');
    expect(row.distanceMeters, 5030.0);
    expect(row.sportType, 'run');
    expect(row.isManual, isFalse);
    expect(row.hideStartMeters, 0);
    expect(row.hideEndMeters, 0);
    expect(row.perceivedEffort, isNull);
    expect(await db.select(db.gear).get(), isEmpty);
    await db.close();
  });

  test('a fresh v3 database can store gear', () async {
    final db = AppDatabase.forTesting(
      (await verifier.schemaAt(3)).newConnection(),
    );
    await db
        .into(db.gear)
        .insert(
          GearCompanion.insert(
            id: 'g1',
            name: 'Pegasus',
            createdAt: DateTime(2026, 11, 1),
          ),
        );
    final shoe = await db.select(db.gear).getSingle();
    expect(shoe.kind, 'shoe');
    expect(shoe.alertMeters, 700000);
    expect(shoe.isDefault, isFalse);
    await db.close();
  });

  test('v3 to v4 keeps activities and adds the photos table', () async {
    final schema = await verifier.schemaAt(3);
    schema.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at, distance_meters) "
      "VALUES ('a1', 'Morning Run', 1767254400, 5030.0)",
    );
    final db = AppDatabase.forTesting(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    expect((await db.select(db.activities).get()).single.id, 'a1');
    await db
        .into(db.activityPhotos)
        .insert(
          ActivityPhotosCompanion.insert(
            id: 'p1',
            activityId: 'a1',
            path: 'photos/a1/p1.jpg',
            addedAt: DateTime(2026, 11, 27),
          ),
        );
    expect(await db.select(db.activityPhotos).get(), hasLength(1));
    await db.close();
  });

  test('v4 to v5 marks existing activities as recorded', () async {
    final schema = await verifier.schemaAt(4);
    schema.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at, distance_meters) "
      "VALUES ('a1', 'Morning Run', 1767254400, 5030.0)",
    );
    final db = AppDatabase.forTesting(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    final row = (await db.select(db.activities).get()).single;
    expect(row.source, 'recorded');
    expect(row.externalId, isNull);
    await db.close();
  });

  test('v5 to v6 keeps laps and adds their workout fields', () async {
    final schema = await verifier.schemaAt(5);
    schema.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at) VALUES ('a1', 'Run', 1767254400)",
    );
    schema.rawDatabase.execute(
      'INSERT INTO laps (activity_id, "index", start_time, end_time, '
      'start_meters, end_meters, start_lat, start_lon, end_lat, end_lon, '
      "duration_ms) VALUES ('a1', 1, 1767254400, 1767254500, 0, 400, 1, 2, 1, 2, 100000)",
    );
    final db = AppDatabase.forTesting(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    final lap = (await db.select(db.laps).get()).single;
    expect(lap.endMeters, 400);
    expect(lap.label, isNull);
    await db.close();
  });

  test('v6 to v7 adds segments and keeps activities', () async {
    final schema = await verifier.schemaAt(6);
    schema.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at) VALUES ('a1', 'Run', 1767254400)",
    );
    final db = AppDatabase.forTesting(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    expect((await db.select(db.activities).get()).single.id, 'a1');
    expect(await db.select(db.segments).get(), isEmpty);
    await db.close();
  });

  test('v7 to v8 keeps points and adds heart rate', () async {
    final schema = await verifier.schemaAt(7);
    schema.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at) VALUES ('a1', 'Run', 1767254400)",
    );
    schema.rawDatabase.execute(
      'INSERT INTO gps_points (activity_id, sequence, lat, lon, timestamp) '
      "VALUES ('a1', 0, 12.9, 77.5, 1767254400)",
    );
    final db = AppDatabase.forTesting(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    final pt = (await db.select(db.gpsPoints).get()).single;
    expect(pt.heartRate, isNull);
    expect((await db.select(db.activities).get()).single.maxHeartRate, isNull);
    await db.close();
  });

  test('v8 to v9 adds routes and keeps activities', () async {
    final schema = await verifier.schemaAt(8);
    schema.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at) VALUES ('a1', 'Run', 1767254400)",
    );
    final db = AppDatabase.forTesting(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    expect((await db.select(db.activities).get()).single.id, 'a1');
    expect(await db.select(db.routes).get(), isEmpty);
    await db.close();
  });

  test('v9 to v10 adds weather and keeps routes', () async {
    final schema = await verifier.schemaAt(9);
    schema.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at) VALUES ('a1', 'Run', 1767254400)",
    );
    final db = AppDatabase.forTesting(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    expect((await db.select(db.activities).get()).single.id, 'a1');
    expect(await db.select(db.activityWeather).get(), isEmpty);
    await db.close();
  });

  test('v10 to v11 adds empty strength totals and keeps activities', () async {
    final schema = await verifier.schemaAt(10);
    schema.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at, sport_type) "
      "VALUES ('a1', 'Gym', 1767254400, 'weight_training')",
    );
    final db = AppDatabase.forTesting(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    final row = (await db.select(db.activities).get()).single;
    expect(row.name, 'Gym');
    expect(row.totalWeightKg, isNull);
    expect(row.totalSets, isNull);
    expect(row.totalReps, isNull);
    await db.close();
  });
}
