import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/segment_repository.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/create_segment_screen.dart';
import 'package:aawara_run/presentation/screens/segment_screen.dart';
import 'package:aawara_run/presentation/widgets/segments_section.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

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

  Future<void> run(String id, DateTime at, double pace) async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: id,
            name: Value('Run $id'),
            startedAt: at,
            distanceMeters: const Value(1000),
          ),
        );
    final pts = sim.straight(meters: 1000, paceSecondsPerKm: pace, startAt: at);
    var cum = 0.0;
    for (var i = 0; i < pts.length; i++) {
      if (i > 0) cum += pts[i - 1].distanceTo(pts[i]);
      await db
          .into(db.gpsPoints)
          .insert(
            GpsPointsCompanion.insert(
              activityId: id,
              sequence: i,
              lat: pts[i].lat,
              lon: pts[i].lon,
              timestamp: pts[i].timestamp,
              cumulativeMeters: Value(cum),
              movingMs: Value(pts[i].timestamp.difference(at).inMilliseconds),
            ),
          );
    }
  }

  Future<String> seedSegment(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        await run('slow', DateTime(2026, 11, 1, 7), 400);
        await run('fast', DateTime(2026, 11, 2, 7), 300);
        final repo = SegmentRepository(db, ActivityRepository(db));
        final pts = await ActivityRepository(db).trackPointsFor('slow');
        final seg = await repo.create(
          name: 'Straight',
          activityId: 'slow',
          startIndex: 20,
          endIndex: pts.length - 20,
        );
        await repo.matchAll(seg);
        return seg.id;
      }))!;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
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

  test('ordinals read naturally', () {
    expect(rankText(1, 4), 'Best time');
    expect(rankText(2, 4), '2nd of 4');
    expect(rankText(3, 4), '3rd of 4');
    expect(rankText(11, 20), '11th of 20');
    expect(rankText(22, 30), '22nd of 30');
  });

  testWidgets('a segment is made from part of a run', (tester) async {
    await tester.runAsync(() => run('a', DateTime(2026, 11, 1, 7), 300));
    await pump(tester, const CreateSegmentScreen(activityId: 'a'));
    await tester.enterText(
      find.byKey(const Key('segment-name')),
      'Park straight',
    );
    await tester.tap(find.byKey(const Key('segment-start-plus')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('segment-save')));
    await tester.tap(find.byKey(const Key('segment-save')));
    await settle(tester);
    final saved = (await tester.runAsync(
      () => SegmentRepository(db, ActivityRepository(db)).all(),
    ))!;
    expect(saved.single.name, 'Park straight');
    expect(saved.single.meters, lessThan(1000));
  });

  testWidgets('a run lists its segment times with a rank', (tester) async {
    await seedSegment(tester);
    await pump(tester, const ActivityDetailScreen(activityId: 'slow'));
    final section = find.byKey(const Key('activity-segments'));
    await tester.scrollUntilVisible(
      section,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: section, matching: find.text('Straight')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: section, matching: find.text('2nd of 2')),
      findsOneWidget,
    );
  });

  testWidgets('the segment screen ranks every time and can delete', (
    tester,
  ) async {
    final id = await seedSegment(tester);
    await pump(tester, SegmentScreen(segmentId: id));
    expect(find.text('Straight'), findsWidgets);
    expect(find.byKey(const Key('segment-effort-1')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('segment-effort-1')),
        matching: find.text('Run fast'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('segment-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('segment-delete-confirm')));
    await settle(tester);
    expect(
      await tester.runAsync(
        () => SegmentRepository(db, ActivityRepository(db)).all(),
      ),
      isEmpty,
    );
  });

  testWidgets('the Progress card lists segments with best times', (
    tester,
  ) async {
    await seedSegment(tester);
    await pump(tester, const Scaffold(body: SegmentsCard()));
    expect(find.text('SEGMENTS'), findsOneWidget);
    expect(find.text('Straight'), findsOneWidget);
    expect(find.textContaining('2 runs'), findsOneWidget);
  });

  testWidgets('with no segments the card explains how to make one', (
    tester,
  ) async {
    await pump(tester, const Scaffold(body: SegmentsCard()));
    expect(find.textContaining('open a run'), findsOneWidget);
  });
}
