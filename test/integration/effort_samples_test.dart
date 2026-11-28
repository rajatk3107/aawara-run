import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> effort(
    String id,
    DateTime at,
    double meters,
    int seconds,
  ) async {
    await db
        .into(db.activities)
        .insertOnConflictUpdate(
          ActivitiesCompanion.insert(id: id, startedAt: at),
        );
    await db
        .into(db.bestEfforts)
        .insert(
          BestEffortsCompanion.insert(
            activityId: id,
            distanceMeters: meters,
            label: '$meters',
            seconds: seconds,
          ),
        );
  }

  test('effortsSince returns efforts of 3 km or more since a date', () async {
    await effort('old', DateTime(2026, 1, 1), 5000, 1500);
    await effort('new', DateTime(2026, 11, 1), 5000, 1600);
    await effort('new', DateTime(2026, 11, 1), 1000, 280);
    await effort('new', DateTime(2026, 11, 1), 10000, 3400);
    final s = await ActivityRepository(db).effortsSince(DateTime(2026, 6, 1));
    expect(s.map((e) => (e.activityId, e.meters, e.time.inSeconds)).toSet(), {
      ('new', 5000.0, 1600),
      ('new', 10000.0, 3400),
    });
    expect(s.first.date, DateTime(2026, 11, 1));
  });
}
