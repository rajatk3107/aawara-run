import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/core/utils/formatters.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/domain/engines/replay_timeline.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/widgets/route_map_view.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engines/track_test.dart' show buildTrack;
import '../support/sim_route.dart';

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

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<ReplayTimeline> pumpDetail(WidgetTester tester) async {
    await tester.runAsync(() async {
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'a1',
              name: const Value('Loop'),
              startedAt: DateTime(2026, 11, 3, 7),
              distanceMeters: const Value(500),
            ),
          );
      for (var i = 0; i < 6; i++) {
        await db
            .into(db.gpsPoints)
            .insert(
              GpsPointsCompanion.insert(
                activityId: 'a1',
                sequence: i,
                lat: 12.97 + i * 0.0008,
                lon: 77.59,
                timestamp: DateTime(2026, 11, 3, 7, 0, i * 20),
              ),
            );
      }
    });
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const ActivityDetailScreen(activityId: 'a1'),
        ),
      ),
    );
    await settle(tester);
    final track = await tester.runAsync(
      () => container.read(activityTrackProvider('a1').future),
    );
    return ReplayTimeline(track!);
  }

  String dist(double m) => Fmt.distance(m);

  testWidgets('play replays the route and ends on the full distance', (
    tester,
  ) async {
    final timeline = await pumpDetail(tester);
    expect(find.byKey(const Key('replay-hud')), findsNothing);
    await tester.tap(find.byKey(const Key('replay-play')));
    await tester.pump();
    expect(find.byKey(const Key('replay-hud')), findsOneWidget);
    await tester.pump(const Duration(seconds: 13));
    final end = timeline.at(1);
    expect(find.text(dist(end.meters)), findsWidgets);
    expect(find.text(Fmt.duration(end.moving)), findsOneWidget);
  });

  testWidgets('scrubbing jumps to that moment', (tester) async {
    final timeline = await pumpDetail(tester);
    await tester.tap(find.byKey(const Key('replay-play')));
    await tester.pump();
    tester.widget<Slider>(find.byKey(const Key('replay-scrub'))).onChanged!(
      0.5,
    );
    await tester.pump();
    final mid = timeline.at(0.5);
    expect(find.text(Fmt.duration(mid.moving)), findsOneWidget);
    expect(find.text(dist(mid.meters)), findsWidgets);
  });

  testWidgets('speed toggles and close ends the replay', (tester) async {
    await pumpDetail(tester);
    await tester.tap(find.byKey(const Key('replay-play')));
    await tester.pump();
    expect(find.text('1×'), findsOneWidget);
    await tester.tap(find.byKey(const Key('replay-speed')));
    await tester.pump();
    expect(find.text('2×'), findsOneWidget);
    await tester.tap(find.byKey(const Key('replay-close')));
    await tester.pump();
    expect(find.byKey(const Key('replay-hud')), findsNothing);
    expect(find.byKey(const Key('replay-play')), findsOneWidget);
  });

  testWidgets('a map in replay draws the route done so far and a marker', (
    tester,
  ) async {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    final track = buildTrack(sim.straight(meters: 600)).points;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RouteMapView(points: track, height: 300, replayProgress: 0.5),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('replay-marker')), findsOneWidget);
    final layer = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
    expect(layer.polylines, hasLength(3));
    expect(layer.polylines.last.points.length, lessThan(track.length));
  });
}
