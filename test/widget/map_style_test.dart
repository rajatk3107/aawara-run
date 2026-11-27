import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/maps/tile_sources.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/run_summary_screen.dart';
import 'package:aawara_run/presentation/widgets/route_map_view.dart';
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

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> seed(WidgetTester tester, RunSettings settings) =>
      tester.runAsync(() async {
        await SettingsRepository(db).save(settings);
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
                  cumulativeMeters: Value(i * 89.0),
                  movingMs: Value(i * 20000),
                ),
              );
        }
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

  RouteMapView map(WidgetTester tester) =>
      tester.widget<RouteMapView>(find.byType(RouteMapView).first);

  testWidgets('the activity map follows the map style setting', (tester) async {
    await seed(tester, const RunSettings(mapStyle: MapStyle.satellite));
    await pump(tester, const ActivityDetailScreen(activityId: 'a1'));
    expect(map(tester).source.id, TileSource.esriSatellite.id);
    expect(map(tester).offline, isFalse);
  });

  testWidgets('the layers button switches the style and saves it', (
    tester,
  ) async {
    await seed(tester, const RunSettings());
    await pump(tester, const ActivityDetailScreen(activityId: 'a1'));
    await tester.tap(find.byKey(const Key('map-layers')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('map-style-grey')));
    await settle(tester);
    expect(map(tester).source.id, TileSource.esriLight.id);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.mapStyle, MapStyle.grey);
  });

  testWidgets('with online maps off the activity map is drawn offline', (
    tester,
  ) async {
    await seed(tester, const RunSettings(useOnlineMaps: false));
    await pump(tester, const ActivityDetailScreen(activityId: 'a1'));
    expect(map(tester).offline, isTrue);
  });

  testWidgets('the run summary maps follow the setting too', (tester) async {
    await seed(tester, const RunSettings(mapStyle: MapStyle.light));
    await pump(tester, const RunSummaryScreen(activityId: 'a1'));
    for (final m in tester.widgetList<RouteMapView>(
      find.byType(RouteMapView),
    )) {
      expect(m.source.id, TileSource.osm.id);
    }
    expect(find.byType(RouteMapView), findsWidgets);
  });
}
