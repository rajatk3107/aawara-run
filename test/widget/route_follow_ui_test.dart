import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/location/device_location_source.dart';
import 'package:aawara_run/data/repositories/route_repository.dart';
import 'package:aawara_run/domain/models/saved_route.dart';
import 'package:aawara_run/presentation/screens/run_screen.dart';
import 'package:aawara_run/presentation/widgets/route_map.dart';
import 'package:aawara_run/presentation/widgets/route_map_view.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Silent extends DeviceLocationSource {
  @override
  Future<bool> ensurePermission() async => true;
  @override
  Future<bool> locationServicesEnabled() async => true;
  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  const lat0 = 12.9716, lon0 = 77.5946;
  final line = [
    for (var m = 0; m <= 500; m += 10) Geo.offset(lat0, lon0, m.toDouble(), 0),
  ];

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        locationSourceFactoryProvider.overrideWithValue(_Silent.new),
        fitnessSnapshotProvider.overrideWith((ref) async => null),
      ],
    );
  });
  tearDown(() async {
    final run = container.read(runControllerProvider);
    if (run.isRecording) await run.discard();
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

  Future<SavedRoute> save(WidgetTester tester) async => (await tester.runAsync(
    () => RouteRepository(db).create('Lake path', line),
  ))!;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(body: RunScreen()),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> stopRun(WidgetTester tester) async {
    await tester.runAsync(
      () => container.read(runControllerProvider).discard(),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  bool guideShown(WidgetTester tester) =>
      tester
          .widgetList<RouteMapView>(find.byType(RouteMapView))
          .any((m) => (m.guide?.length ?? 0) >= 2) ||
      tester
          .widgetList<RouteMap>(find.byType(RouteMap))
          .any((m) => (m.guide?.length ?? 0) >= 2);

  testWidgets('pick a route, start, and it is followed and drawn', (
    tester,
  ) async {
    final r = await save(tester);
    await pump(tester);
    await tester.tap(find.byKey(const Key('route-chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('route-pick-${r.id}')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('route-chip')),
        matching: find.text('Lake path'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('start-button')));
    await settle(tester);
    expect(
      container.read(runControllerProvider).stats.route?.name,
      'Lake path',
    );
    final banner = find.byKey(const Key('route-banner'));
    expect(banner, findsOneWidget);
    expect(
      find.descendant(of: banner, matching: find.textContaining('Lake path')),
      findsOneWidget,
    );
    expect(guideShown(tester), isTrue);
    await stopRun(tester);
  });

  testWidgets('a route chosen on its page is preselected, then cleared', (
    tester,
  ) async {
    final r = await save(tester);
    container.read(pendingRouteProvider.notifier).state = r;
    await pump(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('route-chip')),
        matching: find.text('Lake path'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('start-button')));
    await settle(tester);
    expect(
      container.read(runControllerProvider).stats.route?.name,
      'Lake path',
    );
    expect(container.read(pendingRouteProvider), isNull);
    await stopRun(tester);
  });

  testWidgets('no route chosen means no route banner', (tester) async {
    await save(tester);
    await pump(tester);
    await tester.tap(find.byKey(const Key('start-button')));
    await settle(tester);
    expect(find.byKey(const Key('route-banner')), findsNothing);
    expect(container.read(runControllerProvider).stats.route, isNull);
    await stopRun(tester);
  });

  testWidgets('with no routes the picker says how to make one', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('route-chip')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Maps › Routes'), findsOneWidget);
  });
}
