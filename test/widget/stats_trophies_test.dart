import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/domain/engines/progress_engine.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/presentation/screens/run_summary_screen.dart';
import 'package:aawara_run/presentation/screens/statistics_screen.dart';
import 'package:aawara_run/presentation/screens/trophies_screen.dart';
import 'package:aawara_run/presentation/screens/you_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ActivityFacts f(
  String id,
  DateTime at,
  double km, {
  SportType sport = SportType.run,
  double climb = 0,
}) => ActivityFacts(
  id: id,
  startedAt: at,
  distanceMeters: km * 1000,
  moving: Duration(minutes: (km * 6).round()),
  elevationGain: climb,
  sport: sport,
);

void main() {
  final now = DateTime(2026, 11, 27, 18);
  late AppDatabase db;
  late ProviderContainer container;

  final facts = [
    f('a', DateTime(2026, 11, 2, 5), 10), // early bird, first 10K
    f('b', DateTime(2026, 11, 20, 7), 8),
    f('c', DateTime(2025, 12, 30, 7), 4),
    f('r', DateTime(2026, 11, 10, 7), 40, sport: SportType.ride, climb: 200),
  ];

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        factsProvider.overrideWith((ref) async => facts),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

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
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
  }

  testWidgets('statistics shows the three periods and filters by sport', (
    tester,
  ) async {
    await pump(tester, const StatisticsScreen());
    expect(find.text('LAST 4 WEEKS'), findsOneWidget);
    expect(find.text('THIS YEAR'), findsOneWidget);
    // All sports this year: 10 + 8 + 40 km.
    expect(find.text('58.0 km'), findsOneWidget);
    await tester.tap(find.byKey(const Key('stats-sport-run')));
    await tester.pump();
    expect(find.text('18.0 km'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ALL TIME'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // All-time runs: 10 + 8 + 4.
    expect(find.text('22.0 km'), findsOneWidget);
  });

  testWidgets('trophies show what is earned, with dates, and what is next', (
    tester,
  ) async {
    await pump(tester, const TrophiesScreen());
    expect(find.text('First 10K'), findsOneWidget);
    expect(find.text('Early bird'), findsOneWidget);
    expect(find.text('2 Nov 2026'), findsWidgets);
    expect(find.text('50 km this month'), findsOneWidget);
    expect(find.text('November 50K'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('First half marathon'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('10.0 / 21.1 km'), findsOneWidget);
  });

  testWidgets('You opens statistics and trophies', (tester) async {
    await pump(tester, const Scaffold(body: YouScreen()));
    expect(find.textContaining('Trophies'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-stats')));
    await tester.pumpAndSettle();
    expect(find.byType(StatisticsScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-trophies')));
    await tester.pumpAndSettle();
    expect(find.byType(TrophiesScreen), findsOneWidget);
  });

  testWidgets('the run summary lists the trophies the activity earned', (
    tester,
  ) async {
    await tester.runAsync(
      () => db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'a',
              name: const Value('Dawn 10K'),
              startedAt: DateTime(2026, 11, 2, 5),
              distanceMeters: const Value(10000),
            ),
          ),
    );
    await pump(tester, const RunSummaryScreen(activityId: 'a'));
    expect(find.byKey(const Key('new-trophies')), findsOneWidget);
    expect(find.text('First 10K'), findsOneWidget);
    expect(find.text('Early bird'), findsOneWidget);
  });
}
