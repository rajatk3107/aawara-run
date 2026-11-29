import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/goal_repository.dart';
import 'package:aawara_run/domain/models/goal.dart';
import 'package:aawara_run/presentation/screens/best_efforts_screen.dart';
import 'package:aawara_run/presentation/screens/home_screen.dart';
import 'package:aawara_run/presentation/screens/monthly_recap_screen.dart';
import 'package:aawara_run/presentation/screens/progress_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Friday 27 Nov 2026, 18:00. Its week starts Monday 23 Nov.
  final now = DateTime(2026, 11, 27, 18);
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      tileCacheProvider.overrideWith((ref) async => null),
      clockProvider.overrideWithValue(() => now),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> run(String id, DateTime at,
          {double km = 5, int min = 30, String sport = 'run'}) =>
      db.into(db.activities).insert(ActivitiesCompanion.insert(
            id: id,
            name: Value('Run $id'),
            startedAt: at,
            distanceMeters: Value(km * 1000),
            movingMs: Value(min * 60000),
            sportType: Value(sport),
          ));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump();
    }
  }

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: home),
      ),
    ));
    await settle(tester);
  }

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data!;

  testWidgets('Progress shows this week, the chart and records',
      (tester) async {
    await tester.runAsync(() async {
      await run('a', DateTime(2026, 11, 25, 7));
      await db.into(db.personalRecords).insert(
          PersonalRecordsCompanion.insert(
            distanceMeters: 5000,
            label: '5K',
            bestSeconds: 1500,
            achievedAt: DateTime(2026, 11, 25, 7),
            activityId: 'a',
          ));
    });
    await pump(tester, const ProgressScreen());
    expect(find.text('PROGRESS'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const Key('this-week')),
            matching: find.text('5.00')),
        findsOneWidget);
    expect(find.byKey(const Key('progress-chart')), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.byKey(const Key('record-card')), 300,
        scrollable: scrollable);
    await tester.tap(find.byKey(const Key('record-card')));
    await settle(tester);
    expect(find.byType(BestEffortsScreen), findsOneWidget);
  });

  testWidgets('a metric chip switches the summary unit', (tester) async {
    await tester.runAsync(() async {
      await run('a', DateTime(2026, 11, 25, 7), km: 5, min: 30);
      await run('b', DateTime(2026, 11, 26, 7), km: 3, min: 20);
    });
    await pump(tester, const ProgressScreen());
    expect(textOf(tester, const Key('chart-summary')), contains('8.0 km'));

    await tester.tap(find.byKey(const Key('metric-count')));
    await tester.pump();
    expect(textOf(tester, const Key('chart-summary')), contains('2 activities'));

    await tester.tap(find.byKey(const Key('metric-time')));
    await tester.pump();
    expect(textOf(tester, const Key('chart-summary')), contains('50m'));
  });

  testWidgets('compare shows the change against the previous window',
      (tester) async {
    await tester.runAsync(() async {
      await run('a', DateTime(2026, 11, 20, 7), km: 10);
      await run('b', DateTime(2026, 10, 10, 7), km: 7);
    });
    await pump(tester, const ProgressScreen());
    await tester.tap(find.byKey(const Key('range-1M')));
    await tester.pump();
    expect(textOf(tester, const Key('chart-summary')),
        '10.0 km · ▲ 3.0 km vs previous');
  });

  testWidgets('the streak card opens the calendar', (tester) async {
    await tester.runAsync(() async {
      await run('a', DateTime(2026, 11, 25, 7));
      await run('b', DateTime(2026, 11, 18, 7));
    });
    await pump(tester, const ProgressScreen());
    final card = find.byKey(const Key('streak-card'));
    expect(find.descendant(of: card, matching: find.text('2 weeks')),
        findsOneWidget);
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byKey(const Key('cal-active')), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('cal-prev')));
    await tester.pumpAndSettle();
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.byKey(const Key('cal-active')), findsNothing);
  });

  testWidgets('adding a goal shows its progress bar and saves it',
      (tester) async {
    await tester.runAsync(() => run('a', DateTime(2026, 11, 25, 7)));
    await pump(tester, const ProgressScreen());
    final add = find.text('Add goal');
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('goal-target')), '20');
    await tester.pump();
    await tester.tap(find.byKey(const Key('goal-save')));
    await settle(tester);

    final goalCard = find.byKey(const Key('goal-card'));
    expect(goalCard, findsOneWidget);
    expect(find.descendant(of: goalCard, matching: find.text('5.0 / 20 km')),
        findsOneWidget);
    final saved = await tester.runAsync(() => GoalRepository(db).load());
    expect(saved, [
      const Goal(
          period: GoalPeriod.week, metric: GoalMetric.distance, target: 20000),
    ]);
  });

  testWidgets('the training log shows a bubble for each active day',
      (tester) async {
    await tester.runAsync(() async {
      await run('a', DateTime(2026, 11, 24, 7));
      await run('b', DateTime(2026, 11, 24, 19));
      await run('c', DateTime(2026, 11, 26, 7));
      await run('d', DateTime(2026, 11, 18, 7));
    });
    await pump(tester, const ProgressScreen());
    final entry = find.byKey(const Key('training-log-card'));
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await settle(tester);
    expect(
        find.descendant(
            of: find.byType(AppBar), matching: find.text('Training log')),
        findsOneWidget);
    expect(find.byKey(const Key('log-bubble')), findsNWidgets(3));
  });

  testWidgets('the monthly recap card opens the recap', (tester) async {
    await tester.runAsync(() => run('a', DateTime(2026, 11, 25, 7)));
    await pump(tester, const ProgressScreen());
    final card = find.byKey(const Key('recap-card'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await settle(tester);
    expect(find.byType(MonthlyRecapScreen), findsOneWidget);
  });

  testWidgets('the sport selector keeps rides out of running totals',
      (tester) async {
    await tester.runAsync(() async {
      await run('a', DateTime(2026, 11, 25, 7), km: 5);
      await run('b', DateTime(2026, 11, 26, 7), km: 30, sport: 'ride');
    });
    await pump(tester, const ProgressScreen());
    final week = find.byKey(const Key('this-week'));
    expect(find.descendant(of: week, matching: find.text('35.00')),
        findsOneWidget);
    await tester.tap(find.byKey(const Key('progress-sport-run')));
    await tester.pump();
    expect(find.descendant(of: week, matching: find.text('5.00')),
        findsOneWidget);
    expect(textOf(tester, const Key('chart-summary')), startsWith('5.0 km'));
  });

  testWidgets('with a single sport there is no selector', (tester) async {
    await tester.runAsync(() => run('a', DateTime(2026, 11, 25, 7)));
    await pump(tester, const ProgressScreen());
    expect(find.byKey(const Key('progress-sport-all')), findsNothing);
  });

  testWidgets('Home shows the streak and the first goal', (tester) async {
    await tester.runAsync(() async {
      await run('a', DateTime(2026, 11, 25, 7));
      await run('b', DateTime(2026, 11, 18, 7));
      await GoalRepository(db).save(const [
        Goal(period: GoalPeriod.week, metric: GoalMetric.runs, target: 3),
      ]);
    });
    await pump(tester, const HomeScreen());
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.byKey(const Key('home-goal')), 300,
        scrollable: scrollable);
    expect(
        find.descendant(
            of: find.byKey(const Key('home-streak')),
            matching: find.text('2 week streak')),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const Key('home-goal')),
            matching: find.text('1 / 3 activities')),
        findsOneWidget);
  });

  testWidgets('Home lists every activity, not just the last few',
      (tester) async {
    await tester.runAsync(() async {
      for (var i = 1; i <= 6; i++) {
        await run('$i', DateTime(2026, 11, 20 + i, 7));
      }
    });
    await pump(tester, const HomeScreen());
    // The oldest of the six is the last card; before, Home stopped at 3.
    for (var i = 0; i < 30 && find.text('Run 1').evaluate().isEmpty; i++) {
      await tester.drag(
          find.byType(CustomScrollView).first, const Offset(0, -500));
      await settle(tester);
    }
    expect(find.text('Run 1'), findsOneWidget);
  });
}
