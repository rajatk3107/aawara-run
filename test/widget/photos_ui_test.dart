import 'dart:convert';
import 'dart:io';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:aawara_run/domain/models/activity_photo.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/you_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

void main() {
  late AppDatabase db;
  late Directory root;
  late PhotoRepository photos;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    root = Directory.systemTemp.createTempSync('photos-ui');
    final docs = Directory(p.join(root.path, 'docs'))..createSync();
    photos = PhotoRepository(db, docsDir: () async => docs);
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        photoRepositoryProvider.overrideWithValue(photos),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<List<ActivityPhoto>> seed(
    WidgetTester tester,
    String id, {
    required DateTime at,
    int count = 2,
  }) async {
    return (await tester.runAsync(() async {
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: id,
              name: Value('Run $id'),
              startedAt: at,
            ),
          );
      final sources = [
        for (var i = 0; i < count; i++)
          (File(p.join(root.path, '$id-$i.png'))..writeAsBytesSync(_png)).path,
      ];
      return photos.addPhotos(id, sources);
    }))!;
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

  testWidgets('the activity shows its photos and opens the viewer', (
    tester,
  ) async {
    await seed(tester, 'a1', at: DateTime(2026, 11, 3));
    await pump(tester, const ActivityDetailScreen(activityId: 'a1'));
    expect(find.byKey(const Key('photo-strip')), findsOneWidget);
    await tester.tap(find.byKey(const Key('strip-photo-1')));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);
  });

  testWidgets('deleting in the viewer removes the photo', (tester) async {
    final added = await seed(tester, 'a1', at: DateTime(2026, 11, 3));
    await pump(tester, const ActivityDetailScreen(activityId: 'a1'));
    await tester.tap(find.byKey(const Key('strip-photo-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photo-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(find.text('1 of 1'), findsOneWidget);
    expect(await tester.runAsync(() => photos.photosFor('a1')), hasLength(1));
    expect(File(added.first.path).existsSync(), isFalse);
  });

  testWidgets('You › Photos lists every photo, newest activity first', (
    tester,
  ) async {
    await seed(tester, 'old', at: DateTime(2026, 10, 1), count: 1);
    await seed(tester, 'new', at: DateTime(2026, 11, 20), count: 2);
    await pump(tester, const Scaffold(body: YouScreen()));
    await tester.tap(find.text('Photos'));
    await settle(tester);
    expect(find.byKey(const Key('grid-photo-2')), findsOneWidget);
    await tester.tap(find.byKey(const Key('grid-photo-2')));
    await tester.pumpAndSettle();
    expect(find.text('3 of 3'), findsOneWidget);
    expect(find.byKey(const Key('photo-open-activity')), findsOneWidget);
  });

  testWidgets('You › Photos explains itself when empty', (tester) async {
    await pump(tester, const Scaffold(body: YouScreen()));
    await tester.tap(find.text('Photos'));
    await settle(tester);
    expect(
      find.text('Photos you add to activities show up here.'),
      findsOneWidget,
    );
  });

  testWidgets('a photo whose file is gone shows a placeholder', (tester) async {
    final added = await seed(tester, 'a1', at: DateTime(2026, 11, 3), count: 1);
    File(added.single.path).deleteSync();
    await pump(tester, const ActivityDetailScreen(activityId: 'a1'));
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
  });
}
