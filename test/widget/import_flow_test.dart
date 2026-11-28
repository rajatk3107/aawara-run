import 'dart:io';

import 'package:aawara_run/application/import_service.dart';
import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/backup/document_picker.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/import/imported_activity.dart';
import 'package:aawara_run/data/import/strava_archive.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/settings_screen.dart';
import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _FakeImport extends ImportService {
  _FakeImport(AppDatabase db, Directory dir)
    : super(
        activities: ActivityRepository(db),
        photos: PhotoRepository(db, docsDir: () async => dir),
        tempDir: () async => dir,
      );

  ImportPreview preview = ImportPreview(
    total: 86,
    duplicates: 2,
    withoutGps: 3,
    bySport: const {SportType.ride: 70},
    first: DateTime.utc(2018, 7, 10),
    last: DateTime.utc(2026, 11, 28),
  );
  var archiveRuns = 0;
  bool? mergedDuplicates;
  ImportResult result = const ImportResult(imported: 84, skipped: 2);
  final files = <String>[];
  String? fileResult = 'new-id';
  Object? fileError;

  @override
  Future<ImportPreview> previewArchive(StravaArchive archive) async => preview;

  @override
  Future<ImportResult> importArchive(
    StravaArchive archive, {
    void Function(int, int)? onProgress,
    bool Function()? isCancelled,
    bool mergeDuplicates = false,
  }) async {
    archiveRuns++;
    mergedDuplicates = mergeDuplicates;
    onProgress?.call(86, 86);
    return result;
  }

  @override
  Future<String?> importFile(String path) async {
    files.add(path);
    if (fileError != null) throw fileError!;
    return fileResult;
  }
}

class _Picker extends DocumentPicker {
  _Picker(this.path);
  String? path;
  @override
  Future<String?> open({List<String> mimes = const []}) async => path;
}

void main() {
  late AppDatabase db;
  late Directory root;
  late _FakeImport service;
  late _Picker picker;
  late String zipPath;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    root = Directory.systemTemp.createTempSync('import-ui');
    service = _FakeImport(db, root);
    zipPath = p.join(root.path, 'export.zip');
    File(zipPath).writeAsBytesSync(
      ZipEncoder().encode(
        Archive()..addFile(
          ArchiveFile.string(
            'activities.csv',
            'Activity ID,Activity Name\n1,Run\n',
          ),
        ),
      ),
    );
    picker = _Picker(zipPath);
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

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
          importServiceProvider.overrideWithValue(service),
          documentPickerProvider.overrideWithValue(picker),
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

  testWidgets('a Strava export shows what it holds, then imports', (
    tester,
  ) async {
    await pump(tester);
    await tapRow(tester, 'import-archive');
    expect(find.text('Import from Strava?'), findsOneWidget);
    expect(find.text('86 activities · Jul 2018 – Nov 2026'), findsOneWidget);
    expect(find.text('84 new'), findsOneWidget);
    expect(find.text('2 already here (skipped)'), findsOneWidget);
    expect(find.text('3 without GPS (kept as manual)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('import-confirm')));
    await settle(tester);
    expect(service.archiveRuns, 1);
    expect(find.text('Imported 84 · 2 already here'), findsOneWidget);
  });

  testWidgets('cancelling the preview imports nothing', (tester) async {
    await pump(tester);
    await tapRow(tester, 'import-archive');
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(service.archiveRuns, 0);
  });

  testWidgets('an export with nothing new says so', (tester) async {
    service.preview = const ImportPreview(
      total: 5,
      duplicates: 5,
      withoutGps: 0,
      bySport: {},
    );
    await pump(tester);
    await tapRow(tester, 'import-archive');
    expect(
      find.text('Everything in that export is already here'),
      findsOneWidget,
    );
    expect(find.text('Import from Strava?'), findsNothing);
  });

  testWidgets('a re-import can add duplicates\' notes and photos', (
    tester,
  ) async {
    service.preview = const ImportPreview(
      total: 86,
      duplicates: 86,
      mergeable: 1,
      withoutGps: 3,
      bySport: {},
    );
    service.result = const ImportResult(skipped: 85, merged: 1);
    await pump(tester);
    await tapRow(tester, 'import-archive');
    expect(find.text('Import from Strava?'), findsOneWidget);
    final toggle = find.descendant(
      of: find.byKey(const Key('import-merge-dups')),
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(toggle).value, isTrue);
    await tester.tap(find.byKey(const Key('import-confirm')));
    await settle(tester);
    expect(service.mergedDuplicates, isTrue);
    expect(
      find.text('Imported 0 · 1 added to activities here · 85 already here'),
      findsOneWidget,
    );
  });

  testWidgets('turning that off just skips them', (tester) async {
    service.preview = const ImportPreview(
      total: 86,
      duplicates: 3,
      mergeable: 1,
      withoutGps: 3,
      bySport: {},
    );
    await pump(tester);
    await tapRow(tester, 'import-archive');
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('import-merge-dups')),
        matching: find.byType(Switch),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('import-confirm')));
    await settle(tester);
    expect(service.mergedDuplicates, isFalse);
  });

  testWidgets('a zip that is not an export explains why', (tester) async {
    File(zipPath).writeAsBytesSync(
      ZipEncoder().encode(Archive()..addFile(ArchiveFile.string('a.txt', 'x'))),
    );
    await pump(tester);
    await tapRow(tester, 'import-archive');
    expect(find.textContaining("isn't a Strava export"), findsOneWidget);
  });

  testWidgets('a single file imports and opens the activity', (tester) async {
    picker.path = '/cache/incoming/Lunch Run.gpx';
    await pump(tester);
    await tapRow(tester, 'import-file');
    expect(service.files, ['/cache/incoming/Lunch Run.gpx']);
    expect(find.byType(ActivityDetailScreen), findsOneWidget);
  });

  testWidgets('a file already here is not imported twice', (tester) async {
    service.fileResult = null;
    await pump(tester);
    await tapRow(tester, 'import-file');
    expect(find.text('That activity is already here'), findsOneWidget);
  });

  testWidgets('an unreadable file shows why', (tester) async {
    service.fileError = const ImportFormatException(
      'Aawara Run can import GPX, FIT and TCX files',
    );
    await pump(tester);
    await tapRow(tester, 'import-file');
    expect(
      find.text('Aawara Run can import GPX, FIT and TCX files'),
      findsOneWidget,
    );
  });

  testWidgets('import is refused while a recording is unfinished', (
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
    await tapRow(tester, 'import-archive');
    expect(find.text('Finish or discard your recording first'), findsOneWidget);
    expect(service.archiveRuns, 0);
  });
}
