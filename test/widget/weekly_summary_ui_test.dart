import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/weekly_summary_service.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/device/weekly_notifier.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/presentation/screens/settings_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Notifier implements WeeklyNotifier {
  bool allow = true;
  bool asked = false;
  int cancels = 0;
  (DateTime, String, String)? scheduled;
  @override
  Future<bool> requestPermission() async {
    asked = true;
    return allow;
  }

  @override
  Future<void> schedule(DateTime at, String title, String body) async =>
      scheduled = (at, title, body);
  @override
  Future<void> cancel() async {
    cancels++;
    scheduled = null;
  }
}

void main() {
  late AppDatabase db;
  late _Notifier notifier;
  late ProviderContainer container;
  final now = DateTime(2026, 11, 28, 12);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    notifier = _Notifier();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        weeklyNotifierProvider.overrideWithValue(notifier),
        clockProvider.overrideWithValue(() => now),
        fitnessSnapshotProvider.overrideWith((ref) async => null),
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

  Future<void> addRun(DateTime at, double km) => db
      .into(db.activities)
      .insert(
        ActivitiesCompanion.insert(
          id: 'r${at.millisecondsSinceEpoch}',
          name: const Value('Run'),
          startedAt: at,
          distanceMeters: Value(km * 1000),
          sportType: const Value('run'),
        ),
      );

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const SettingsScreen(),
        ),
      ),
    );
    await settle(tester);
  }

  Finder toggle() => find.descendant(
    of: find.byKey(const Key('setting-weekly')),
    matching: find.byType(Switch),
  );

  Future<void> tapToggle(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byKey(const Key('setting-weekly')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const Key('setting-weekly')));
    await tester.pumpAndSettle();
    await tester.tap(toggle());
    await settle(tester);
  }

  testWidgets('turning it on asks first, then schedules Monday 08:00', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addRun(DateTime(2026, 11, 24, 7), 5);
      await addRun(DateTime(2026, 11, 26, 7), 7);
    });
    await pump(tester);
    await tapToggle(tester);
    expect(notifier.asked, isTrue);
    expect(notifier.scheduled!.$1, DateTime(2026, 11, 30, 8));
    expect(notifier.scheduled!.$3, 'Last week: 2 runs, 12.0 km');
    final s = await tester.runAsync(() => SettingsRepository(db).load());
    expect(s!.weeklySummary, isTrue);
  });

  testWidgets('a refusal leaves it off and says why', (tester) async {
    notifier.allow = false;
    await pump(tester);
    await tapToggle(tester);
    expect(find.textContaining('Notifications are off'), findsOneWidget);
    expect(notifier.scheduled, isNull);
    final s = await tester.runAsync(() => SettingsRepository(db).load());
    expect(s!.weeklySummary, isFalse);
  });

  testWidgets('turning it off cancels', (tester) async {
    await tester.runAsync(() async {
      await SettingsRepository(db).save(const RunSettings(weeklySummary: true));
      await addRun(DateTime(2026, 11, 24, 7), 5);
    });
    await pump(tester);
    await tapToggle(tester);
    expect(notifier.cancels, greaterThan(0));
    final s = await tester.runAsync(() => SettingsRepository(db).load());
    expect(s!.weeklySummary, isFalse);
  });

  testWidgets('a change in activities reschedules with new totals', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await SettingsRepository(db).save(const RunSettings(weeklySummary: true));
      await addRun(DateTime(2026, 11, 24, 7), 5);
    });
    await tester.runAsync(() => rescheduleWeeklySummary(container.read));
    expect(notifier.scheduled!.$3, 'Last week: 1 run, 5.0 km');
    await tester.runAsync(() async {
      await addRun(DateTime(2026, 11, 27, 7), 3);
      await rescheduleWeeklySummary(container.read);
    });
    expect(notifier.scheduled!.$3, 'Last week: 2 runs, 8.0 km');
  });

  testWidgets('with it off, rescheduling does nothing', (tester) async {
    await tester.runAsync(() async {
      await addRun(DateTime(2026, 11, 24, 7), 5);
      await rescheduleWeeklySummary(container.read);
    });
    expect(notifier.scheduled, isNull);
    expect(notifier.cancels, 0);
  });
}
