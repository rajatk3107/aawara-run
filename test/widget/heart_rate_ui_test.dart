import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/settings_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
      ],
    );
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

  Future<void> seed(WidgetTester tester, {required bool withHr}) =>
      tester.runAsync(() async {
        await db
            .into(db.activities)
            .insert(
              ActivitiesCompanion.insert(
                id: 'r1',
                name: const Value('Run'),
                startedAt: DateTime(2026, 11, 20, 7),
                distanceMeters: const Value(900),
                sportType: const Value('run'),
                avgHeartRate: Value(withHr ? 150 : null),
                maxHeartRate: Value(withHr ? 170 : null),
              ),
            );
        for (var i = 0; i <= 300; i++) {
          await db
              .into(db.gpsPoints)
              .insert(
                GpsPointsCompanion.insert(
                  activityId: 'r1',
                  sequence: i,
                  lat: 12.97 + i * 3 / 111000,
                  lon: 77.59,
                  timestamp: DateTime(
                    2026,
                    11,
                    20,
                    7,
                  ).add(Duration(seconds: i)),
                  heartRate: Value(withHr ? 130 + i ~/ 8 : null),
                ),
              );
        }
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
    await settle(tester);
  }

  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(
      f,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
  }

  testWidgets('a run with heart rate shows averages, effort and zones', (
    tester,
  ) async {
    await seed(tester, withHr: true);
    await pump(tester, const ActivityDetailScreen(activityId: 'r1'));
    await scrollTo(tester, find.byKey(const Key('hr-section')));
    // 130 + i ~/ 8 over 301 points averages 148, peaks at 167.
    expect(find.text('148'), findsWidgets);
    expect(find.text('167'), findsWidgets);
    expect(find.byKey(const Key('hr-effort')), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('hr-zones')));
    expect(find.textContaining('Threshold'), findsWidgets);
  });

  testWidgets('a run without heart rate shows no heart-rate section', (
    tester,
  ) async {
    await seed(tester, withHr: false);
    await pump(tester, const ActivityDetailScreen(activityId: 'r1'));
    await scrollTo(tester, find.text('Elevation Gain').last);
    expect(find.byKey(const Key('hr-section')), findsNothing);
  });

  testWidgets('max heart rate set in Settings is saved', (tester) async {
    await pump(tester, const SettingsScreen());
    await scrollTo(tester, find.byKey(const Key('setting-max-hr')));
    await tester.tap(find.byKey(const Key('setting-max-hr')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('hr-field')), '186');
    await tester.tap(find.byKey(const Key('hr-save')));
    await settle(tester);
    final s = await tester.runAsync(() => SettingsRepository(db).load());
    expect(s!.maxHeartRate, 186);
  });
}
