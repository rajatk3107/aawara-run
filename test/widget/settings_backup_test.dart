import 'dart:io';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/backup/backup_service.dart';
import 'package:aawara_run/data/backup/document_picker.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/presentation/screens/settings_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBackup extends BackupService {
  _FakeBackup(AppDatabase db)
    : super(
        db: db,
        docsDir: () async => Directory.systemTemp,
        tempDir: () async => Directory.systemTemp,
      );

  DateTime? last;
  Object? inspectError;
  final restored = <String>[];

  @override
  Future<File> create() async => File('/tmp/aawara-run-backup-2026-11-27.zip');

  @override
  Future<BackupInfo> inspect(File zip) async {
    if (inspectError != null) throw inspectError!;
    return BackupInfo(
      createdAt: DateTime(2026, 11, 20, 8),
      schemaVersion: 3,
      activityCount: 3,
      files: const [],
    );
  }

  @override
  Future<BackupInfo> restore(File zip) async {
    restored.add(zip.path);
    return inspect(zip);
  }

  @override
  Future<DateTime?> lastBackupAt() async => last;

  @override
  Future<void> markBackedUp(DateTime at) async => last = at;
}

class _FakePicker extends DocumentPicker {
  bool saveResult = true;
  String? openResult = '/cache/restore/backup.zip';
  final saved = <(String, String)>[];

  @override
  Future<bool> saveAs(
    String path, {
    required String name,
    String mime = 'application/zip',
  }) async {
    saved.add((path, name));
    return saveResult;
  }

  @override
  Future<String?> open({List<String> mimes = const []}) async => openResult;
}

void main() {
  late AppDatabase db;
  late _FakeBackup backup;
  late _FakePicker picker;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    backup = _FakeBackup(db);
    picker = _FakePicker();
  });
  tearDown(() async => db.close());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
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
          backupServiceProvider.overrideWithValue(backup),
          documentPickerProvider.overrideWithValue(picker),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 27, 9)),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const SettingsScreen(),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> tapRow(WidgetTester tester, String key) async {
    final row = find.byKey(Key(key));
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await settle(tester);
  }

  testWidgets('back up now saves the zip and shows the date', (tester) async {
    await pump(tester);
    await tester.scrollUntilVisible(
      find.text('Never backed up'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapRow(tester, 'backup-now');
    expect(picker.saved.single, (
      '/tmp/aawara-run-backup-2026-11-27.zip',
      'aawara-run-backup-2026-11-27.zip',
    ));
    expect(find.text('Backup saved'), findsOneWidget);
    expect(backup.last, DateTime(2026, 11, 27, 9));
    expect(find.text('Last backup: 27 Nov 2026'), findsOneWidget);
  });

  testWidgets('a cancelled save changes nothing', (tester) async {
    picker.saveResult = false;
    await pump(tester);
    await tapRow(tester, 'backup-now');
    expect(find.text('Backup saved'), findsNothing);
    expect(backup.last, isNull);
  });

  testWidgets('restore asks first, then restores', (tester) async {
    await pump(tester);
    await tapRow(tester, 'backup-restore');
    expect(find.text('Restore backup?'), findsOneWidget);
    expect(
      find.textContaining('From 20 Nov 2026 · 3 activities'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('restore-confirm')));
    await settle(tester);
    expect(backup.restored, ['/cache/restore/backup.zip']);
    expect(find.text('Restored 3 activities'), findsOneWidget);
  });

  testWidgets('cancelling the dialog restores nothing', (tester) async {
    await pump(tester);
    await tapRow(tester, 'backup-restore');
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(backup.restored, isEmpty);
  });

  testWidgets('a file that is not a backup shows why', (tester) async {
    backup.inspectError = const BackupFormatException(
      "That file isn't an Aawara Run backup",
    );
    await pump(tester);
    await tapRow(tester, 'backup-restore');
    expect(find.text("That file isn't an Aawara Run backup"), findsOneWidget);
    expect(find.text('Restore backup?'), findsNothing);
  });

  testWidgets('restore is refused while a recording is unfinished', (
    tester,
  ) async {
    await tester.runAsync(
      () => db
          .into(db.userSettings)
          .insert(
            UserSettingsCompanion.insert(key: 'active_session', value: '{}'),
          ),
    );
    await pump(tester);
    await tapRow(tester, 'backup-restore');
    expect(find.text('Finish or discard your recording first'), findsOneWidget);
    expect(find.text('Restore backup?'), findsNothing);
  });
}
