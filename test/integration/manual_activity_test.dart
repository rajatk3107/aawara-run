import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ActivityRepository repo;
  final morning = DateTime(2026, 11, 20, 7);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ActivityRepository(db);
  });
  tearDown(() => db.close());

  test('manual run stores distance, time, pace and isManual', () async {
    final id = await repo.saveManual(
      details: const ActivityDetails(name: 'Treadmill 5K', sport: SportType.run),
      startedAt: morning,
      duration: const Duration(minutes: 30),
      distanceMeters: 5000,
    );
    final row = (await repo.activityById(id))!;
    expect(row.isManual, isTrue);
    expect(row.name, 'Treadmill 5K');
    expect(row.distanceMeters, 5000);
    expect(row.movingMs, const Duration(minutes: 30).inMilliseconds);
    expect(row.elapsedMs, const Duration(minutes: 30).inMilliseconds);
    expect(row.avgPaceSecondsPerKm, closeTo(360, 0.001));
    expect(row.avgSpeedKmh, closeTo(10, 0.001));
    expect(row.endedAt, morning.add(const Duration(minutes: 30)));
    expect(row.calories, greaterThan(0));
  });

  test('zero-distance yoga saves with no pace and no crash', () async {
    final id = await repo.saveManual(
      details: const ActivityDetails(name: '', sport: SportType.yoga),
      startedAt: morning,
      duration: const Duration(minutes: 45),
    );
    final row = (await repo.activityById(id))!;
    expect(row.sportType, 'yoga');
    expect(row.name, 'Morning Yoga');
    expect(row.avgPaceSecondsPerKm, 0);
    expect(row.avgSpeedKmh, 0);
    expect(row.calories, greaterThanOrEqualTo(0));
  });

  test('rejects zero duration, out-of-range distance and future start',
      () async {
    const d = ActivityDetails(name: 'x', sport: SportType.run);
    expect(
        () => repo.saveManual(
            details: d, startedAt: morning, duration: Duration.zero),
        throwsArgumentError);
    expect(
        () => repo.saveManual(
            details: d,
            startedAt: morning,
            duration: const Duration(minutes: 1),
            distanceMeters: -5),
        throwsArgumentError);
    expect(
        () => repo.saveManual(
            details: d,
            startedAt: morning,
            duration: const Duration(minutes: 1),
            distanceMeters: 1000001),
        throwsArgumentError);
    expect(
        () => repo.saveManual(
            details: d,
            startedAt: DateTime.now().add(const Duration(hours: 1)),
            duration: const Duration(minutes: 1)),
        throwsArgumentError);
    expect(await repo.allActivities(), isEmpty);
  });

  test('manual activities appear in the list and are skipped by allTracks',
      () async {
    await repo.saveManual(
      details: const ActivityDetails(name: 'Gym', sport: SportType.weightTraining),
      startedAt: morning,
      duration: const Duration(minutes: 40),
    );
    expect((await repo.allActivities()).length, 1);
    expect(await repo.allTracks(), isEmpty);
  });

  test('details like tag and effort are stored too', () async {
    final id = await repo.saveManual(
      details: const ActivityDetails(
        name: 'Long one',
        sport: SportType.run,
        tag: ActivityTag.longRun,
        perceivedEffort: 6,
      ),
      startedAt: morning,
      duration: const Duration(hours: 2),
      distanceMeters: 20000,
    );
    final d = (await repo.detailsFor(id))!;
    expect(d.tag, ActivityTag.longRun);
    expect(d.perceivedEffort, 6);
  });
}
