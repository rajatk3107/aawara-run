import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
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

  Future<void> pump(WidgetTester tester, String id) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: ActivityDetailScreen(activityId: id),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> add(String id, {String? description, String? notes}) => db
      .into(db.activities)
      .insert(
        ActivitiesCompanion.insert(
          id: id,
          name: const Value('Morning Weight Training'),
          startedAt: DateTime(2026, 11, 28, 7, 21),
          elapsedMs: const Value(3315000),
          movingMs: const Value(3315000),
          sportType: const Value('weight_training'),
          isManual: const Value(true),
          description: Value(description),
          privateNotes: Value(notes),
        ),
      );

  testWidgets('the description and private notes show under the title', (
    tester,
  ) async {
    await tester.runAsync(
      () => add(
        'w',
        description: '11.1 Strain\n\nLogged with hevyapp.com\n\nBench: 3 x 10',
        notes: 'Left shoulder tight',
      ),
    );
    await pump(tester, 'w');
    final d = find.byKey(const Key('activity-description'));
    expect(d, findsOneWidget);
    expect(
      find.descendant(of: d, matching: find.textContaining('Bench: 3 x 10')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('activity-notes')),
        matching: find.textContaining('Left shoulder tight'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a long description folds, and opens on tap', (tester) async {
    final long = [
      for (var i = 1; i <= 30; i++) 'Set $i: 20 kg x 10',
    ].join('\n');
    await tester.runAsync(() => add('w', description: long));
    await pump(tester, 'w');
    final more = find.byKey(const Key('activity-description-more'));
    expect(more, findsOneWidget);
    await tester.tap(more);
    await tester.pump();
    expect(find.byKey(const Key('activity-description-more')), findsNothing);
  });

  testWidgets('nothing written, nothing shown', (tester) async {
    await tester.runAsync(() => add('w'));
    await pump(tester, 'w');
    expect(find.byKey(const Key('activity-description')), findsNothing);
    expect(find.byKey(const Key('activity-notes')), findsNothing);
  });
}
