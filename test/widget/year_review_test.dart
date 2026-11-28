import 'dart:io';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/share/share_service.dart';
import 'package:aawara_run/presentation/screens/progress_screen.dart';
import 'package:aawara_run/presentation/screens/statistics_screen.dart';
import 'package:aawara_run/presentation/screens/year_review_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late Directory tmp;
  late ProviderContainer container;
  final shared = <String>[];
  var now = DateTime(2026, 12, 5, 9);

  ProviderContainer make() => ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      tileCacheProvider.overrideWith((ref) async => null),
      clockProvider.overrideWithValue(() => now),
      fitnessSnapshotProvider.overrideWith((ref) async => null),
      shareServiceProvider.overrideWithValue(
        ShareService(
          tempDir: () async => tmp,
          sheet: (path, {text, mime = 'image/png'}) async => shared.add(path),
        ),
      ),
    ],
  );

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('year');
    shared.clear();
    now = DateTime(2026, 12, 5, 9);
    container = make();
  });
  tearDown(() async {
    container.dispose();
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> run(String id, DateTime at, double km) async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: id,
            name: Value('Run $id'),
            startedAt: at,
            distanceMeters: Value(km * 1000),
            movingMs: const Value(30 * 60000),
            sportType: const Value('run'),
          ),
        );
    for (var i = 0; i < 20; i++) {
      await db
          .into(db.gpsPoints)
          .insert(
            GpsPointsCompanion.insert(
              activityId: id,
              sequence: i,
              lat: 12.9716 + i * 0.0002,
              lon: 77.5946,
              timestamp: at.add(Duration(seconds: i * 10)),
            ),
          );
    }
  }

  Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
    await run('a', DateTime(2026, 3, 1, 7), 21.1);
    await run('b', DateTime(2026, 6, 5, 7), 10);
    await run('c', DateTime(2026, 6, 20, 7), 15);
    await run('old', DateTime(2025, 5, 1, 7), 8);
  });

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

  testWidgets('Progress offers the year in December', (tester) async {
    await seed(tester);
    await pump(tester, const Scaffold(body: ProgressScreen()));
    final card = find.byKey(const Key('year-review-card'));
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('2026')),
      findsWidgets,
    );
  });

  testWidgets('in January it is last year', (tester) async {
    now = DateTime(2027, 1, 10);
    container.dispose();
    container = make();
    await seed(tester);
    await pump(tester, const Scaffold(body: ProgressScreen()));
    final card = find.byKey(const Key('year-review-card'));
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('2026')),
      findsWidgets,
    );
  });

  testWidgets('in November there is none', (tester) async {
    now = DateTime(2026, 11, 28);
    container.dispose();
    container = make();
    await seed(tester);
    await pump(tester, const Scaffold(body: ProgressScreen()));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await settle(tester);
    expect(find.byKey(const Key('year-review-card')), findsNothing);
  });

  testWidgets('the year: totals, then highlights', (tester) async {
    await seed(tester);
    await pump(tester, const YearReviewScreen(year: 2026));
    final totals = find.byKey(const Key('year-card-totals'));
    expect(totals, findsOneWidget);
    expect(
      find.descendant(of: totals, matching: find.text('46.1')),
      findsOneWidget,
    ); // km
    expect(
      find.descendant(of: totals, matching: find.text('3')),
      findsWidgets,
    ); // activities
    await tester.tap(find.byKey(const Key('year-page-1')));
    await tester.pumpAndSettle();
    final highlights = find.byKey(const Key('year-card-highlights'));
    expect(highlights, findsOneWidget);
    expect(
      find.descendant(of: highlights, matching: find.text('JUNE')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: highlights, matching: find.textContaining('Run a')),
      findsOneWidget,
    ); // longest
    expect(
      find.descendant(
        of: highlights,
        matching: find.textContaining('3 starts'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a year without activities says so', (tester) async {
    await seed(tester);
    await pump(tester, const YearReviewScreen(year: 2024));
    expect(find.text('No activities in 2024'), findsOneWidget);
  });

  testWidgets('More shares the card as an image', (tester) async {
    await seed(tester);
    await pump(tester, const YearReviewScreen(year: 2026));
    final more = find.byKey(const Key('target-more'));
    await tester.ensureVisible(more);
    await tester.tap(more);
    for (var i = 0; i < 150 && shared.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(shared.single, endsWith('.png'));
  });

  testWidgets('Statistics links to each year', (tester) async {
    await seed(tester);
    await pump(tester, const StatisticsScreen());
    final link = find.byKey(const Key('year-review-2025'));
    await tester.scrollUntilVisible(
      link,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(link);
    await settle(tester);
    expect(find.byType(YearReviewScreen), findsOneWidget);
  });
}
