import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/presentation/screens/settings_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() async => db.close());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          tileCacheProvider.overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const SettingsScreen(),
        ),
      ),
    );
    await settle(tester);
  }

  Finder scrollable() => find.byType(Scrollable).first;

  testWidgets('sections come in the new order', (tester) async {
    await pump(tester);
    // scrollUntilVisible only scrolls down, so finding each in turn proves
    // the order.
    for (final h in const [
      'UNITS',
      'RECORDING',
      'VOICE AND ALERTS',
      'MAP',
      'RECORDS',
      'BACKUP',
      'ABOUT',
    ]) {
      await tester.scrollUntilVisible(
        find.text(h),
        200,
        scrollable: scrollable(),
      );
    }
    expect(find.text('Backup database'), findsNothing);
    expect(find.text('Export GPX'), findsNothing);
  });

  testWidgets('auto-pause for runs persists', (tester) async {
    await pump(tester);
    final row = find.byKey(const Key('setting-autopause-run'));
    await tester.scrollUntilVisible(row, 200, scrollable: scrollable());
    await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await settle(tester);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.autoPauseRun, isTrue);
  });

  testWidgets('the 2 km audio cue persists once voice is on', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(
        db,
      ).save(const RunSettings(voiceAnnouncements: true)),
    );
    await pump(tester);
    final option = find.text('2 km');
    await tester.scrollUntilVisible(option, 200, scrollable: scrollable());
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await settle(tester);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.audioCueIntervalMeters, 2000);
  });

  testWidgets('cue distance is disabled while voice is off', (tester) async {
    await pump(tester);
    final option = find.text('2 km');
    await tester.scrollUntilVisible(option, 200, scrollable: scrollable());
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await settle(tester);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.audioCueIntervalMeters, 1000);
  });

  testWidgets('in miles the cue steps are miles', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(
        db,
      ).save(const RunSettings(useMiles: true, voiceAnnouncements: true)),
    );
    await pump(tester);
    final option = find.text('2 mi');
    await tester.scrollUntilVisible(option, 200, scrollable: scrollable());
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await settle(tester);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.audioCueIntervalMeters, closeTo(3218.688, 1e-6));
  });

  testWidgets('switching to miles keeps the cue step', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(
        const RunSettings(
          voiceAnnouncements: true,
          audioCueIntervalMeters: 2000,
        ),
      ),
    );
    await pump(tester);
    await tester.tap(find.text('Miles'));
    await settle(tester);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.useMiles, isTrue);
    expect(saved.audioCueIntervalMeters, closeTo(3218.688, 1e-6));
  });

  testWidgets('keep screen on is on by default and persists when turned off', (
    tester,
  ) async {
    await pump(tester);
    final row = find.byKey(const Key('setting-keep-awake'));
    await tester.scrollUntilVisible(row, 200, scrollable: scrollable());
    final toggle = find.descendant(of: row, matching: find.byType(Switch));
    expect(tester.widget<Switch>(toggle).value, isTrue);
    await tester.tap(toggle);
    await settle(tester);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.keepScreenOn, isFalse);
  });
}
