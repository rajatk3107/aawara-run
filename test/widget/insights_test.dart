import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/core/utils/formatters.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/domain/engines/daniels.dart';
import 'package:aawara_run/domain/engines/fitness.dart';
import 'package:aawara_run/domain/models/effort_sample.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/insights_screen.dart';
import 'package:aawara_run/presentation/screens/settings_screen.dart';
import 'package:aawara_run/presentation/widgets/predictor_card.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _fitness = Fitness.estimate([
  EffortSample(
    meters: 5000,
    time: const Duration(minutes: 25),
    date: DateTime(2026, 11, 12, 7),
    activityId: 'a',
  ),
], now: DateTime(2026, 11, 28))!;

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  ProviderContainer make({
    FitnessEstimate? fitness,
    bool overrideFitness = true,
  }) => ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      tileCacheProvider.overrideWith((ref) async => null),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 28, 9)),
      if (overrideFitness) fitnessProvider.overrideWith((ref) async => fitness),
      fitnessHistoryProvider.overrideWith(
        (ref) async => [(DateTime(2026, 10), 36.0), (DateTime(2026, 11), 38.0)],
      ),
    ],
  );

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = make(fitness: _fitness);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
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

  testWidgets('the predictor card shows race times and where they come from', (
    tester,
  ) async {
    await pump(tester, const Scaffold(body: PredictorCard()));
    expect(find.text('RACE PREDICTOR'), findsOneWidget);
    expect(
      find.text(Fmt.duration(_fitness.predictions[10000]!)),
      findsOneWidget,
    );
    expect(
      find.text(Fmt.duration(_fitness.predictions[42195]!)),
      findsOneWidget,
    );
    expect(find.textContaining('From your 5K on 12 Nov'), findsOneWidget);
    await tester.tap(find.byKey(const Key('predictor-card')));
    await tester.pumpAndSettle();
    expect(find.byType(InsightsScreen), findsOneWidget);
  });

  testWidgets('without a recent 3 km effort the card says what to do', (
    tester,
  ) async {
    container.dispose();
    container = make(fitness: null);
    await pump(tester, const Scaffold(body: PredictorCard()));
    expect(
      find.text('Run 3 km or more to see your predicted race times'),
      findsOneWidget,
    );
  });

  testWidgets(
    'insights list training paces and zones, per mile in miles mode',
    (tester) async {
      await tester.runAsync(
        () => SettingsRepository(db).save(const RunSettings(useMiles: true)),
      );
      await pump(tester, const InsightsScreen());
      final paces = Daniels.paces(_fitness.vdot);
      expect(
        find.text('${Fmt.pace(paces.threshold, useMiles: true)} /mi'),
        findsWidgets,
      );
      await tester.scrollUntilVisible(
        find.textContaining('Anaerobic'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Anaerobic'), findsOneWidget);
    },
  );

  Future<void> seedRun(WidgetTester tester, {required bool hilly}) =>
      tester.runAsync(() async {
        await db
            .into(db.activities)
            .insert(
              ActivitiesCompanion.insert(
                id: 'r1',
                name: const Value('Hill run'),
                startedAt: DateTime(2026, 11, 20, 7),
                distanceMeters: const Value(1500),
                movingMs: const Value(600000),
                avgPaceSecondsPerKm: const Value(400),
                sportType: const Value('run'),
              ),
            );
        for (var i = 0; i <= 300; i++) {
          await db
              .into(db.gpsPoints)
              .insert(
                GpsPointsCompanion.insert(
                  activityId: 'r1',
                  sequence: i,
                  lat: 12.97 + i * 5 / 111000,
                  lon: 77.59,
                  timestamp: DateTime(
                    2026,
                    11,
                    20,
                    7,
                  ).add(Duration(seconds: i * 2)),
                  altitude: Value(hilly ? 900 + i * 0.4 : 900.0),
                ),
              );
        }
      });

  Future<void> scrollTo(WidgetTester tester, Finder f) => tester
      .scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).first);

  testWidgets('a hilly run shows grade-adjusted pace and pace zones', (
    tester,
  ) async {
    await seedRun(tester, hilly: true);
    await pump(tester, const ActivityDetailScreen(activityId: 'r1'));
    await scrollTo(tester, find.text('Grade Adj. Pace'));
    expect(find.text('Grade Adj. Pace'), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('pace-zones')));
    expect(find.textContaining('Endurance'), findsOneWidget);
  });

  testWidgets('a flat run shows no grade-adjusted pace', (tester) async {
    await seedRun(tester, hilly: false);
    await pump(tester, const ActivityDetailScreen(activityId: 'r1'));
    await scrollTo(tester, find.byKey(const Key('pace-zones')));
    expect(find.text('Grade Adj. Pace'), findsNothing);
  });

  testWidgets('a threshold pace set in Settings wins', (tester) async {
    await pump(tester, const SettingsScreen());
    final row = find.byKey(const Key('setting-threshold'));
    await scrollTo(tester, row);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('threshold-field')), '5:30');
    await tester.tap(find.byKey(const Key('threshold-save')));
    await settle(tester);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.thresholdPaceOverride, 330);
    expect(
      await tester.runAsync(() => container.read(thresholdPaceProvider.future)),
      330,
    );
  });
}
