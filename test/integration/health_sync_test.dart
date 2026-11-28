import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/device/health_sync.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime.utc(2026, 11, 20, 7);

  test('samples line up with the nearest point within 10 s', () {
    final points = [
      for (var i = 0; i < 6; i++) t0.add(Duration(seconds: i * 5)),
    ];
    final samples = [
      (t0.add(const Duration(seconds: 1)), 120),
      (t0.add(const Duration(seconds: 9)), 130),
      (t0.add(const Duration(seconds: 60)), 170), // too far from any point
    ];
    expect(alignHeartRate(points, samples), [120, 130, 130, 130, null, null]);
    expect(alignHeartRate(points, const []), List.filled(6, null));
  });

  test('heart rate can be added to a saved activity', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: 'a',
            startedAt: t0,
            name: const Value('Run'),
          ),
        );
    for (var i = 0; i < 4; i++) {
      await db
          .into(db.gpsPoints)
          .insert(
            GpsPointsCompanion.insert(
              activityId: 'a',
              sequence: i,
              lat: 1,
              lon: 2,
              timestamp: t0.add(Duration(seconds: i)),
            ),
          );
    }
    final repo = ActivityRepository(db);
    await repo.setHeartRates('a', [110, null, 130, 150]);
    expect(await repo.heartRatesFor('a'), [110, null, 130, 150]);
    final row = (await repo.activityById('a'))!;
    expect(row.avgHeartRate, 130);
    expect(row.maxHeartRate, 150);
  });
}
