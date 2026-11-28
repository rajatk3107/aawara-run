import 'dart:io';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/route_repository.dart';
import 'package:aawara_run/data/share/share_service.dart';
import 'package:aawara_run/domain/models/activity_track.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/presentation/app_shell.dart';
import 'package:aawara_run/presentation/app_tabs.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/heatmap_screen.dart';
import 'package:aawara_run/presentation/screens/routes_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late Directory tmp;
  late ProviderContainer container;
  final shared = <(String, String)>[];
  const lat0 = 12.9716, lon0 = 77.5946;
  final line = [
    for (var m = 0; m <= 500; m += 10) Geo.offset(lat0, lon0, m.toDouble(), 0),
  ];

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('routes');
    shared.clear();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        heatmapTracksProvider.overrideWith((ref) async => const []),
        shareServiceProvider.overrideWithValue(
          ShareService(
            tempDir: () async => tmp,
            sheet: (path, {text, mime = 'image/png'}) async =>
                shared.add((path, mime)),
          ),
        ),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 100));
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

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await settle(tester);
  }

  testWidgets('Maps opens the routes list, which invites you to draw one', (
    tester,
  ) async {
    await pump(tester, const Scaffold(body: HeatmapScreen()));
    await tap(tester, 'maps-routes');
    expect(find.byType(RoutesScreen), findsOneWidget);
    expect(find.byKey(const Key('route-draw')), findsOneWidget);
  });

  testWidgets('the Maps header with runs also opens routes', (tester) async {
    container.dispose();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        heatmapTracksProvider.overrideWith(
          (ref) async => [
            ActivityTrack(
              activityId: 'a',
              name: 'Run',
              sport: SportType.run,
              startedAt: DateTime(2026, 11, 1),
              points: [
                for (final (i, (lat, lon)) in line.indexed)
                  GpsPoint(
                    lat: lat,
                    lon: lon,
                    timestamp: DateTime(2026, 11, 1).add(Duration(seconds: i)),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
    await pump(tester, const Scaffold(body: HeatmapScreen()));
    await tap(tester, 'maps-routes');
    expect(find.byType(RoutesScreen), findsOneWidget);
  });

  testWidgets('an activity can be saved as a route', (tester) async {
    final t0 = DateTime(2026, 11, 20, 7);
    await tester.runAsync(() async {
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'r1',
              name: const Value('Morning run'),
              startedAt: t0,
              distanceMeters: const Value(500),
              elapsedMs: const Value(150000),
              sportType: const Value('run'),
            ),
          );
      for (final (i, (lat, lon)) in line.indexed) {
        await db
            .into(db.gpsPoints)
            .insert(
              GpsPointsCompanion.insert(
                activityId: 'r1',
                sequence: i,
                lat: lat,
                lon: lon,
                timestamp: t0.add(Duration(seconds: i * 3)),
              ),
            );
      }
    });
    await pump(tester, const ActivityDetailScreen(activityId: 'r1'));
    await tap(tester, 'activity-more');
    await tap(tester, 'route-save');
    await tester.enterText(find.byKey(const Key('route-name')), 'Lake path');
    await tap(tester, 'route-name-save');
    expect(find.text('Saved to your routes'), findsOneWidget);
    final all = await tester.runAsync(() => RouteRepository(db).all());
    expect(all!.single.name, 'Lake path');
    expect(all.single.sourceActivityId, 'r1');
  });

  testWidgets('the route page shows it, renames and deletes it', (
    tester,
  ) async {
    final r = (await tester.runAsync(
      () => RouteRepository(db).create('Lake path', line),
    ))!;
    await pump(tester, const RoutesScreen());
    await tap(tester, 'route-${r.id}');
    expect(find.byType(RouteScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('route-distance')),
        matching: find.textContaining('0.50'),
      ),
      findsOneWidget,
    );
    await tap(tester, 'route-rename');
    await tester.enterText(find.byKey(const Key('route-name')), 'River loop');
    await tap(tester, 'route-name-save');
    expect(find.text('River loop'), findsWidgets);
    await tap(tester, 'route-delete');
    await tap(tester, 'route-delete-confirm');
    expect(find.byType(RouteScreen), findsNothing);
    expect(await tester.runAsync(() => RouteRepository(db).all()), isEmpty);
    expect(find.byKey(const Key('route-draw')), findsOneWidget);
  });

  testWidgets('a route shares as a GPX file', (tester) async {
    final r = (await tester.runAsync(
      () => RouteRepository(db).create('Lake path', line),
    ))!;
    await pump(tester, RouteScreen(routeId: r.id));
    await tap(tester, 'route-share');
    for (var i = 0; i < 50 && shared.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
    expect(shared, hasLength(1));
    expect(shared.single.$1, endsWith('.gpx'));
    expect(shared.single.$2, 'application/gpx+xml');
    expect(File(shared.single.$1).readAsStringSync(), contains('<trkpt'));
  });

  testWidgets('Run this route goes to Record with the route chosen', (
    tester,
  ) async {
    final r = (await tester.runAsync(
      () => RouteRepository(db).create('Lake path', line),
    ))!;
    await pump(tester, RouteScreen(routeId: r.id));
    await tap(tester, 'route-run');
    expect(container.read(pendingRouteProvider)?.id, r.id);
    expect(container.read(selectedTabProvider), AppTab.record);
  });
}
