import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/presentation/screens/best_efforts_screen.dart';
import 'package:aawara_run/presentation/screens/share_activity_screen.dart';
import 'package:aawara_run/presentation/share/share_card.dart';
import 'package:aawara_run/presentation/share/share_template.dart';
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

  /// Stores a 5K effort of [seconds] in an activity on [day].
  Future<void> effort(
    String id,
    DateTime day,
    int seconds, {
    double meters = 5000,
    String label = '5K',
  }) async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: id,
            name: Value('Run $id'),
            startedAt: day,
            distanceMeters: const Value(6000),
          ),
        );
    await db
        .into(db.bestEfforts)
        .insert(
          BestEffortsCompanion.insert(
            activityId: id,
            distanceMeters: meters,
            label: label,
            seconds: seconds,
          ),
        );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> pump(WidgetTester tester, double meters) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: BestEffortsScreen(initialMeters: meters),
        ),
      ),
    );
    await settle(tester);
  }

  test('effortsAtDistance lists every effort fastest first', () async {
    await effort('a', DateTime(2026, 3, 1), 1700);
    await effort('b', DateTime(2026, 4, 1), 1500);
    await effort('c', DateTime(2026, 5, 1), 400, meters: 1000, label: '1K');
    final list = await ActivityRepository(db).effortsAtDistance(5000);
    expect(list.map((e) => e.activityId), ['b', 'a']);
    expect(list.first.activityName, 'Run b');
    expect(list.first.seconds, 1500);
  });

  testWidgets('analysis shows the top three in order', (tester) async {
    await tester.runAsync(() async {
      await effort('a', DateTime(2026, 3, 1), 1700);
      await effort('b', DateTime(2026, 4, 1), 1500);
      await effort('c', DateTime(2026, 5, 1), 1600);
      await effort('d', DateTime(2026, 6, 1), 1800);
    });
    await pump(tester, 5000);
    final first = tester.getTopLeft(find.byKey(const Key('podium-1')));
    final second = tester.getTopLeft(find.byKey(const Key('podium-2')));
    expect(
      find.descendant(
        of: find.byKey(const Key('podium-1')),
        matching: find.text('25:00'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('podium-2')),
        matching: find.text('26:40'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('podium-3')),
        matching: find.text('28:20'),
      ),
      findsOneWidget,
    );
    expect(first.dx, lessThan(second.dx));
  });

  testWidgets('Top 10 is capped at ten', (tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 12; i++) {
        await effort('r$i', DateTime(2026, 1, i + 1), 1500 + i * 10);
      }
    });
    await pump(tester, 5000);
    await tester.tap(find.text('Top 10'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('top10-row'), skipOffstage: false),
      findsNWidgets(10),
    );
  });

  testWidgets('the year filter limits the list', (tester) async {
    await tester.runAsync(() async {
      await effort('old', DateTime(2025, 6, 1), 1700);
      await effort('new1', DateTime(2026, 6, 1), 1600);
      await effort('new2', DateTime(2026, 7, 1), 1650);
    });
    await pump(tester, 5000);
    expect(
      find.byKey(const Key('effort-row'), skipOffstage: false),
      findsNWidgets(3),
    );
    await tester.tap(find.byKey(const Key('year-2025')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('effort-row'), skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('an unrun distance shows the empty state', (tester) async {
    await pump(tester, 42195);
    expect(find.text('No MARATHON yet'), findsOneWidget);
    expect(find.text('Record a run'), findsOneWidget);
  });

  testWidgets('sharing opens the PR medal with the fastest time', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await effort('a', DateTime(2026, 3, 1), 1700);
      await effort('b', DateTime(2026, 4, 1), 1500);
    });
    await pump(tester, 5000);
    await tester.tap(find.byKey(const Key('share-pr')));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(find.byType(ShareActivityScreen), findsOneWidget);
    // The first card is the one that gets exported.
    final exported = find.byType(ShareCard).first;
    final card = tester.widget<ShareCard>(exported);
    expect(card.template, ShareTemplate.prMedal);
    expect(card.data.activityId, 'b');
    expect(
      find.descendant(of: exported, matching: find.text('25:00')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: exported, matching: find.text('5K')),
      findsOneWidget,
    );
  });

  test(
    'the best-over-time line sits mid-chart when the best never changed',
    () {
      expect(progressionY(382, fast: 382, slow: 382, height: 140), 70);
      expect(progressionY(300, fast: 300, slow: 400, height: 140), 12);
      expect(progressionY(400, fast: 300, slow: 400, height: 140), 128);
    },
  );
}
