import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/plan_repository.dart';
import 'package:aawara_run/domain/models/training_plan.dart';
import 'package:aawara_run/presentation/screens/plan_screen.dart';
import 'package:aawara_run/presentation/screens/run_screen.dart';
import 'package:aawara_run/presentation/widgets/plan_cards.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 28, 8);
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        clockProvider.overrideWithValue(() => now),
        factsProvider.overrideWith((ref) async => const []),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark(), home: home),
      ),
    );
    await settle(tester);
  }

  Future<void> seed(WidgetTester tester, PlanSession today) => tester.runAsync(
    () => PlanRepository(db).save(
      TrainingPlan(
        goal: PlanGoal.tenK,
        raceDate: DateTime(2027, 2, 7),
        runsPerWeek: 3,
        days: [
          PlanDay(DateTime(2026, 11, 28), today),
          PlanDay(
            DateTime(2027, 2, 7),
            const PlanSession(SessionKind.race, 10000),
          ),
        ],
      ),
    ),
  );

  testWidgets('a 10K plan is set up from the Progress card', (tester) async {
    await pump(
      tester,
      const Scaffold(body: SingleChildScrollView(child: PlanCard())),
    );
    expect(find.text('Plan for a 5K or 10K'), findsOneWidget);
    await tester.tap(find.byKey(const Key('plan-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan-goal-tenK')));
    await tester.tap(find.byKey(const Key('plan-runs-4')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('plan-create')));
    await tester.tap(find.byKey(const Key('plan-create')));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.byType(PlanScreen), findsOneWidget);
    final saved = (await tester.runAsync(() => PlanRepository(db).load()))!;
    expect(saved.goal, PlanGoal.tenK);
    expect(saved.runsPerWeek, 4);
    expect(find.textContaining('Week'), findsWidgets);
  });

  testWidgets('Home shows today\'s session', (tester) async {
    await seed(tester, const PlanSession(SessionKind.easy, 6000));
    await pump(tester, const Scaffold(body: PlanTodayCard()));
    expect(find.text('Today: Easy run · 6.0 km'), findsOneWidget);
  });

  testWidgets('Home says when today is a rest day', (tester) async {
    await tester.runAsync(
      () => PlanRepository(db).save(
        TrainingPlan(
          goal: PlanGoal.fiveK,
          raceDate: DateTime(2027, 1, 31),
          runsPerWeek: 3,
          days: [
            PlanDay(
              DateTime(2026, 12, 1),
              const PlanSession(SessionKind.easy, 5000),
            ),
          ],
        ),
      ),
    );
    await pump(tester, const Scaffold(body: PlanTodayCard()));
    expect(find.text('Rest day'), findsOneWidget);
    expect(find.textContaining('Next: Tue'), findsOneWidget);
  });

  testWidgets('Record preselects today\'s workout', (tester) async {
    await seed(
      tester,
      const PlanSession(
        SessionKind.intervals,
        7000,
        workoutId: 'intervals-6x400',
      ),
    );
    await pump(tester, const Scaffold(body: RunScreen()));
    expect(find.text('Intervals 6 × 400 m'), findsOneWidget);
  });

  testWidgets('ending a plan removes it', (tester) async {
    await seed(tester, const PlanSession(SessionKind.easy, 6000));
    await pump(tester, const PlanScreen());
    await tester.tap(find.byKey(const Key('plan-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan-end-confirm')));
    await settle(tester);
    expect(await tester.runAsync(() => PlanRepository(db).load()), isNull);
  });
}
