import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/device/health_sync.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/settings_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Health implements HealthSync {
  bool allow = true;
  List<(DateTime, int)> samples = const [];
  final written = <HealthActivity>[];
  @override
  Future<bool> requestAccess() async => allow;
  @override
  Future<bool> writeActivity(HealthActivity a) async {
    written.add(a);
    return true;
  }

  @override
  Future<List<(DateTime, int)>> heartRate(DateTime from, DateTime to) async =>
      samples;
}

void main() {
  late AppDatabase db;
  late _Health health;
  late ProviderContainer container;
  // Recent, so Health Connect can still share it.
  final t0 = DateTime.now().subtract(const Duration(days: 2));

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    health = _Health();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        healthSyncProvider.overrideWithValue(health),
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

  Finder toggle() => find.descendant(
    of: find.byKey(const Key('setting-hc-write')),
    matching: find.byType(Switch),
  );

  testWidgets('sending runs to Health Connect asks first and saves', (
    tester,
  ) async {
    await pump(tester, const SettingsScreen());
    await scrollTo(tester, find.byKey(const Key('setting-hc-write')));
    await tester.tap(toggle());
    await settle(tester);
    final s = await tester.runAsync(() => SettingsRepository(db).load());
    expect(s!.healthConnectWrite, isTrue);
  });

  testWidgets('a refusal leaves it off and says why', (tester) async {
    health.allow = false;
    await pump(tester, const SettingsScreen());
    await scrollTo(tester, find.byKey(const Key('setting-hc-write')));
    await tester.tap(toggle());
    await settle(tester);
    expect(find.textContaining("access wasn't given"), findsOneWidget);
    final s = await tester.runAsync(() => SettingsRepository(db).load());
    expect(s!.healthConnectWrite, isFalse);
  });

  testWidgets('heart rate can be filled in from Health Connect', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'r1',
              name: const Value('Run'),
              startedAt: t0,
              distanceMeters: const Value(300),
              elapsedMs: const Value(100000),
              sportType: const Value('run'),
            ),
          );
      for (var i = 0; i <= 100; i++) {
        await db
            .into(db.gpsPoints)
            .insert(
              GpsPointsCompanion.insert(
                activityId: 'r1',
                sequence: i,
                lat: 12.97 + i * 3 / 111000,
                lon: 77.59,
                timestamp: t0.add(Duration(seconds: i)),
              ),
            );
      }
    });
    health.samples = [
      for (var s = 0; s <= 100; s += 5) (t0.add(Duration(seconds: s)), 140),
    ];
    await pump(tester, const ActivityDetailScreen(activityId: 'r1'));
    final button = find.byKey(const Key('hc-fill-hr'));
    await scrollTo(tester, button);
    await tester.tap(button);
    await settle(tester);
    expect(find.byKey(const Key('hr-section')), findsOneWidget);
    expect(find.byKey(const Key('hc-fill-hr')), findsNothing);
  });

  testWidgets('older activities offer no Health Connect button', (
    tester,
  ) async {
    // Health Connect only shares about 30 days back, so it can't help.
    final old = DateTime.now().subtract(const Duration(days: 40));
    await tester.runAsync(() async {
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'old',
              name: const Value('Run'),
              startedAt: old,
              distanceMeters: const Value(300),
              elapsedMs: const Value(100000),
              sportType: const Value('run'),
            ),
          );
      for (var i = 0; i <= 100; i++) {
        await db
            .into(db.gpsPoints)
            .insert(
              GpsPointsCompanion.insert(
                activityId: 'old',
                sequence: i,
                lat: 12.97 + i * 3 / 111000,
                lon: 77.59,
                timestamp: old.add(Duration(seconds: i)),
              ),
            );
      }
    });
    await pump(tester, const ActivityDetailScreen(activityId: 'old'));
    // Scroll past where the button would be, so it would have been built.
    await scrollTo(tester, find.text('Elevation'));
    expect(find.byKey(const Key('hc-fill-hr')), findsNothing);
  });
}
