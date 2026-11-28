import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/device/incoming_files.dart';
import 'package:aawara_run/data/device/screen_awake.dart';
import 'package:aawara_run/application/import_service.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'dart:io';
import 'package:aawara_run/data/location/device_location_source.dart';
import 'package:aawara_run/presentation/app_shell.dart';
import 'package:aawara_run/presentation/app_tabs.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Grants permission and never emits a fix, so a run "starts" with no GPS.
class _GrantedSilentSource extends DeviceLocationSource {
  @override
  Future<bool> ensurePermission() async => true;

  @override
  Future<bool> locationServicesEnabled() async => true;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}
}

class _FakeAwake extends ScreenAwake {
  final calls = <bool>[];
  @override
  Future<void> set(bool on) async => calls.add(on);
}

class _Incoming extends IncomingFiles {
  _Incoming(this.path);
  final String? path;
  @override
  Future<String?> take() async => path;
}

class _Importer extends ImportService {
  _Importer(AppDatabase db)
    : super(
        activities: ActivityRepository(db),
        photos: PhotoRepository(db, docsDir: () async => Directory.systemTemp),
        tempDir: () async => Directory.systemTemp,
      );
  final files = <String>[];
  @override
  Future<String?> importFile(String path) async {
    files.add(path);
    return null;
  }
}

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late _FakeAwake awake;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    awake = _FakeAwake();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        locationSourceFactoryProvider.overrideWithValue(
          _GrantedSilentSource.new,
        ),
        startupRecordsCheckProvider.overrideWithValue(false),
        screenAwakeProvider.overrideWithValue(awake),
      ],
    );
  });

  tearDown(() async {
    final run = container.read(runControllerProvider);
    if (run.isRecording) await run.discard();
    container.dispose();
    await db.close();
  });

  Future<void> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark(), home: const AppShell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Finder tabLabel(String label) => find.descendant(
    of: find.byKey(const Key('bottom-bar')),
    matching: find.text(label),
  );

  testWidgets(
    'bottom bar shows Home, Maps, Record, Progress, You left to right',
    (tester) async {
      await pumpShell(tester);
      final xs = [
        for (final l in ['Home', 'Maps', 'Record', 'Progress', 'You'])
          tester.getCenter(tabLabel(l)).dx,
      ];
      for (var i = 1; i < xs.length; i++) {
        expect(xs[i], greaterThan(xs[i - 1]), reason: 'tab $i out of order');
      }
    },
  );

  testWidgets('Record sits in the middle as a lime circle', (tester) async {
    await pumpShell(tester);
    final circle = tester.widget<Container>(
      find.byKey(const Key('tab-record')),
    );
    final deco = circle.decoration! as BoxDecoration;
    expect(deco.shape, BoxShape.circle);
    expect(deco.color, AppColors.lime);
  });

  testWidgets('selecting AppTab.record shows the run screen', (tester) async {
    await pumpShell(tester);
    container.read(selectedTabProvider.notifier).state = AppTab.record;
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('READY').hitTestable(), findsOneWidget);
  });

  testWidgets('Progress shows the progress tab and You shows the profile', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(tabLabel('Progress'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('PROGRESS').hitTestable(), findsOneWidget);
    await tester.tap(tabLabel('You'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('YOU').hitTestable(), findsOneWidget);
    expect(find.text('Edit profile').hitTestable(), findsOneWidget);
  });

  testWidgets('Home quick start lands on the Record tab', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.text('QUICK START'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(selectedTabProvider), AppTab.record);
    expect(container.read(runControllerProvider).isRecording, isTrue);

    // Stop the run's clock before the widget tree is torn down. Discard
    // touches the database, so it must run on the real event loop.
    await tester.runAsync(
      () => container.read(runControllerProvider).discard(),
    );
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('on start the shell repairs a record left by a deleted run', (
    tester,
  ) async {
    container.dispose();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        locationSourceFactoryProvider.overrideWithValue(
          _GrantedSilentSource.new,
        ),
      ],
    );
    await tester.runAsync(
      () => db
          .into(db.personalRecords)
          .insert(
            PersonalRecordsCompanion.insert(
              distanceMeters: 1000,
              label: '1K',
              bestSeconds: 300,
              achievedAt: DateTime(2026, 11, 6),
              activityId: 'deleted-run',
            ),
          ),
    );
    await pumpShell(tester);
    var left = 1;
    for (var i = 0; i < 100 && left > 0; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      left = (await tester.runAsync(
        () => db.select(db.personalRecords).get(),
      ))!.length;
    }
    expect(left, 0);
  });

  testWidgets('the screen stays on while recording and is released after', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.text('QUICK START'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(awake.calls.last, isTrue);
    await tester.runAsync(
      () => container.read(runControllerProvider).discard(),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(awake.calls.last, isFalse);
  });

  testWidgets('turning the setting off mid-recording lets the screen sleep', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.text('QUICK START'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(awake.calls.last, isTrue);
    await tester.runAsync(
      () => container
          .read(settingsProvider.notifier)
          .mutate((s) => s.copyWith(keepScreenOn: false)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(awake.calls.last, isFalse);
    await tester.runAsync(
      () => container.read(runControllerProvider).discard(),
    );
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('a file opened with the app is imported', (tester) async {
    final importer = _Importer(db);
    container.dispose();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        locationSourceFactoryProvider.overrideWithValue(
          _GrantedSilentSource.new,
        ),
        startupRecordsCheckProvider.overrideWithValue(false),
        screenAwakeProvider.overrideWithValue(awake),
        incomingFilesProvider.overrideWithValue(
          _Incoming('/cache/incoming/Morning.fit'),
        ),
        importServiceProvider.overrideWithValue(importer),
      ],
    );
    await pumpShell(tester);
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
    expect(importer.files, ['/cache/incoming/Morning.fit']);
    expect(find.text('That activity is already here'), findsOneWidget);
  });
}
