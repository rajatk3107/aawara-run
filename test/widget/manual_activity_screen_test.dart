import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/presentation/screens/manual_activity_screen.dart';
import 'package:aawara_run/presentation/screens/you_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      tileCacheProvider.overrideWith((ref) async => null),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump();
    }
  }

  Future<void> pumpOver(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => screen)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await settle(tester);
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('save-manual')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-manual')));
    await settle(tester);
  }

  testWidgets('5 km in 30:00 previews 6:00 /km and saves', (tester) async {
    await pumpOver(tester, const ManualActivityScreen());
    await tester.enterText(find.byKey(const Key('minutes-field')), '30');
    await tester.enterText(find.byKey(const Key('distance-field')), '5');
    await tester.pump();
    expect(find.textContaining('6:00 /km'), findsOneWidget);
    await tapSave(tester);
    final rows = (await tester.runAsync(
        () => ActivityRepository(db).allActivities()))!;
    expect(rows, hasLength(1));
    expect(rows.single.isManual, isTrue);
    expect(rows.single.distanceMeters, 5000);
    expect(rows.single.movingMs, const Duration(minutes: 30).inMilliseconds);
    expect(find.text('open'), findsOneWidget, reason: 'screen closes after saving');
  });

  testWidgets('yoga hides distance and saves with duration only',
      (tester) async {
    await pumpOver(tester, const ManualActivityScreen());
    await tester.tap(find.byKey(const Key('manual-sport')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('sport-search')), 'yoga');
    await tester.pump();
    await tester.tap(find.text('Yoga'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('distance-field')), findsNothing);
    await tester.enterText(find.byKey(const Key('minutes-field')), '45');
    await tapSave(tester);
    final rows = (await tester.runAsync(
        () => ActivityRepository(db).allActivities()))!;
    expect(rows.single.sportType, 'yoga');
    expect(rows.single.distanceMeters, 0);
  });

  testWidgets('saving with no duration shows "Enter a duration"',
      (tester) async {
    await pumpOver(tester, const ManualActivityScreen());
    await tapSave(tester);
    expect(find.text('Enter a duration'), findsOneWidget);
    final rows = (await tester.runAsync(
        () => ActivityRepository(db).allActivities()))!;
    expect(rows, isEmpty);
  });

  testWidgets('a distance over 1000 km is rejected', (tester) async {
    await pumpOver(tester, const ManualActivityScreen());
    await tester.enterText(find.byKey(const Key('minutes-field')), '30');
    await tester.enterText(find.byKey(const Key('distance-field')), '1500');
    await tapSave(tester);
    expect(find.text('Distance must be between 0 and 1000 km'), findsOneWidget);
  });

  testWidgets('the You tab opens the manual activity form', (tester) async {
    await pumpOver(tester, const Scaffold(body: YouScreen()));
    await tester.tap(find.text('Add manual activity'));
    await tester.pumpAndSettle();
    expect(find.byType(ManualActivityScreen), findsOneWidget);
  });
}
