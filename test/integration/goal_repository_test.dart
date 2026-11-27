import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/goal_repository.dart';
import 'package:aawara_run/domain/models/goal.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late GoalRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = GoalRepository(db);
  });
  tearDown(() => db.close());

  test('no goals by default', () async {
    expect(await repo.load(), isEmpty);
  });

  test('goals round-trip in order', () async {
    const goals = [
      Goal(period: GoalPeriod.week, metric: GoalMetric.distance, target: 30000, sport: SportType.run),
      Goal(period: GoalPeriod.month, metric: GoalMetric.runs, target: 12),
    ];
    await repo.save(goals);
    expect(await repo.load(), goals);
    await repo.save(const []);
    expect(await repo.load(), isEmpty);
  });

  test('a corrupted value loads as no goals instead of throwing', () async {
    await db.into(db.userSettings).insertOnConflictUpdate(
        UserSettingsCompanion.insert(key: 'goals', value: '{not json'));
    expect(await repo.load(), isEmpty);
  });
}
