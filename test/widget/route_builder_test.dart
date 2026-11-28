import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/route_repository.dart';
import 'package:aawara_run/data/routing/elevation_service.dart';
import 'package:aawara_run/data/routing/road_router.dart';
import 'package:aawara_run/domain/engines/route_privacy.dart';
import 'package:aawara_run/presentation/screens/route_builder_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Router implements RoadRouter {
  bool fail = false;
  @override
  Future<List<RoutePoint>?> route(RoutePoint a, RoutePoint b) async {
    if (fail) return null;
    final mid = ((a.$1 + b.$1) / 2, (a.$2 + b.$2) / 2);
    return [a, Geo.offset(mid.$1, mid.$2, 0, 50), b];
  }
}

class _Heights implements ElevationService {
  bool fail = false;
  @override
  Future<List<double>?> elevations(List<RoutePoint> pts) async =>
      fail ? null : [for (var i = 0; i < pts.length; i++) 900.0 + i * 2];
}

void main() {
  late AppDatabase db;
  late _Router router;
  late _Heights heights;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    router = _Router();
    heights = _Heights();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        roadRouterProvider.overrideWithValue(router),
        elevationServiceProvider.overrideWithValue(heights),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    // A recent run, so the map opens there at street level.
    await tester.runAsync(() async {
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'a',
              name: const Value('Run'),
              startedAt: DateTime(2026, 11, 1),
            ),
          );
      await db
          .into(db.gpsPoints)
          .insert(
            GpsPointsCompanion.insert(
              activityId: 'a',
              sequence: 0,
              lat: 12.9716,
              lon: 77.5946,
              timestamp: DateTime(2026, 11, 1),
            ),
          );
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RouteBuilderScreen()),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  Future<void> tapMap(WidgetTester tester, Offset delta) async {
    final c = tester.getCenter(find.byKey(const Key('builder-map')));
    await tester.tapAt(c + delta);
    await settle(tester);
  }

  String text(Key k) => (find
      .descendant(of: find.byKey(k), matching: find.byType(Text))
      .evaluate()
      .map((e) => (e.widget as Text).data ?? '')
      .join(' '));

  testWidgets('taps draw a snapped route with distance and climb', (
    tester,
  ) async {
    await open(tester);
    expect(text(const Key('builder-gain')), contains('—'));
    await tapMap(tester, const Offset(0, 150));
    await tapMap(tester, const Offset(0, -150));
    expect(text(const Key('builder-distance')), isNot(contains('0.00')));
    expect(text(const Key('builder-gain')), contains('+'));
    expect(find.text('No connection — drawing straight lines'), findsNothing);
  });

  testWidgets('without a connection it draws straight and says so once', (
    tester,
  ) async {
    router.fail = true;
    heights.fail = true;
    await open(tester);
    await tapMap(tester, const Offset(0, 150));
    await tapMap(tester, const Offset(0, -150));
    await tapMap(tester, const Offset(80, -150));
    expect(find.text('No connection — drawing straight lines'), findsOneWidget);
    expect(text(const Key('builder-gain')), contains('—'));
  });

  testWidgets('undo, then save with a name', (tester) async {
    await open(tester);
    await tapMap(tester, const Offset(0, 150));
    await tapMap(tester, const Offset(0, 0));
    await tapMap(tester, const Offset(0, -150));
    await tester.tap(find.byKey(const Key('builder-undo')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('builder-save')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('route-name')), 'Lake path');
    await tester.tap(find.byKey(const Key('route-name-save')));
    await settle(tester);
    final saved = await tester.runAsync(() => RouteRepository(db).all());
    expect(saved!.single.name, 'Lake path');
    expect(saved.single.gain, isNotNull);
    expect(find.byType(RouteBuilderScreen), findsNothing);
  });

  testWidgets('with follow roads off taps join straight', (tester) async {
    await open(tester);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('builder-snap')),
        matching: find.byType(Switch),
      ),
    );
    await settle(tester);
    await tapMap(tester, const Offset(0, 150));
    await tapMap(tester, const Offset(0, -150));
    await tester.tap(find.byKey(const Key('builder-save')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('route-name')), 'Straight');
    await tester.tap(find.byKey(const Key('route-name-save')));
    await settle(tester);
    final saved = await tester.runAsync(() => RouteRepository(db).all());
    expect(saved!.single.points, hasLength(lessThan(60)));
    // Straight: the route stays on the line between the taps.
    final p = saved.single.points;
    expect(p.every((q) => (q.$2 - p.first.$2).abs() < 1e-6), isTrue);
  });
}
