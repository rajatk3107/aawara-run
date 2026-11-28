import 'dart:io';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/merge_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late Directory docs;
  late ProviderContainer container;
  final t0 = DateTime(2026, 11, 27, 7);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    docs = Directory.systemTemp.createTempSync('merge-ui');
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        photoRepositoryProvider.overrideWithValue(
          PhotoRepository(db, docsDir: () async => docs),
        ),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
    docs.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Manual entries keep these tests about the screen, not the tracks.
  Future<void> add(String id, String name, DateTime at, double km) => db
      .into(db.activities)
      .insert(
        ActivitiesCompanion.insert(
          id: id,
          name: Value(name),
          startedAt: at,
          endedAt: Value(at.add(const Duration(minutes: 30))),
          distanceMeters: Value(km * 1000),
          elapsedMs: const Value(1800000),
          movingMs: const Value(1800000),
          sportType: const Value('run'),
          isManual: const Value(true),
        ),
      );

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

  testWidgets('the activity menu opens the merge picker', (tester) async {
    await tester.runAsync(() async {
      await add('a', 'Morning Run', t0, 5);
      await add('b', 'Strava copy', t0.add(const Duration(minutes: 1)), 5.1);
    });
    await pump(tester, const ActivityDetailScreen(activityId: 'a'));
    await tester.tap(find.byKey(const Key('activity-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activity-merge')));
    await settle(tester);
    expect(find.byType(MergeScreen), findsOneWidget);
    expect(find.byKey(const Key('merge-pick-b')), findsOneWidget);
  });

  testWidgets('pick, confirm, and they become one', (tester) async {
    await tester.runAsync(() async {
      await add('a', 'Morning Run', t0, 5);
      await add('b', 'Strava copy', t0.add(const Duration(minutes: 1)), 5.1);
      await add('far', 'Far away', t0.add(const Duration(days: 4)), 3);
    });
    await pump(tester, const ActivityDetailScreen(activityId: 'a'));
    await tester.tap(find.byKey(const Key('activity-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activity-merge')));
    await settle(tester);
    expect(find.byKey(const Key('merge-pick-far')), findsNothing);
    await tester.tap(find.byKey(const Key('merge-pick-b')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('merge-go')));
    await tester.pumpAndSettle();
    expect(find.textContaining("can't be undone"), findsOneWidget);
    await tester.tap(find.byKey(const Key('merge-confirm')));
    for (
      var i = 0;
      i < 60 && find.byType(MergeScreen).evaluate().isNotEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester);
    expect(find.byType(MergeScreen), findsNothing);
    expect(find.text('Merged 2 activities'), findsOneWidget);
    final rows = await tester.runAsync(() => db.select(db.activities).get());
    expect(rows!.map((r) => r.id), unorderedEquals(['a', 'far']));
    expect(rows.firstWhere((r) => r.id == 'a').distanceMeters, 5100);
  });

  testWidgets('cancel changes nothing', (tester) async {
    await tester.runAsync(() async {
      await add('a', 'Morning Run', t0, 5);
      await add('b', 'Strava copy', t0.add(const Duration(minutes: 1)), 5.1);
    });
    await pump(tester, const MergeScreen(activityId: 'a'));
    await tester.tap(find.byKey(const Key('merge-pick-b')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('merge-go')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    final rows = await tester.runAsync(() => db.select(db.activities).get());
    expect(rows, hasLength(2));
  });

  testWidgets('nothing nearby says so', (tester) async {
    await tester.runAsync(() => add('a', 'Morning Run', t0, 5));
    await pump(tester, const MergeScreen(activityId: 'a'));
    expect(
      find.textContaining('No other activities within a day'),
      findsOneWidget,
    );
  });
}
