import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/plan_repository.dart';
import 'package:aawara_run/domain/engines/plan_generator.dart';
import 'package:aawara_run/domain/models/training_plan.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('a plan is saved, loaded and cleared', () async {
    final repo = PlanRepository(db);
    expect(await repo.load(), isNull);
    final plan = PlanGenerator.generate(
      goal: PlanGoal.fiveK,
      raceDate: DateTime(2027, 1, 31),
      runsPerWeek: 3,
      today: DateTime(2026, 11, 28),
    );
    await repo.save(plan);
    final back = (await repo.load())!;
    expect(back.goal, PlanGoal.fiveK);
    expect(back.days, hasLength(plan.days.length));
    await repo.clear();
    expect(await repo.load(), isNull);
  });
}
