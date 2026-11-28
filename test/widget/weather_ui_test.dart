import 'dart:async';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/weather/weather_client.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/weather.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/save_activity_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _Client implements WeatherClient {
  final asked = <DateTime>[];
  @override
  Future<Weather?> at(double lat, double lon, DateTime start) async {
    asked.add(start);
    return const Weather(
      temperature: 24.4,
      feelsLike: 26.2,
      humidity: 60,
      windKmh: 12.3,
      code: 0,
    );
  }
}

class _Scripted implements LocationSource {
  _Scripted(this.points);
  final List<GpsPoint> points;
  final _c = StreamController<GpsPoint>.broadcast();
  @override
  Stream<GpsPoint> get stream => _c.stream;
  @override
  Future<void> start() async {
    for (final p in points) {
      _c.add(p);
    }
  }

  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late _Client client;
  late ProviderContainer container;
  final t0 = DateTime(2026, 11, 27, 6, 30);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    client = _Client();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        weatherClientProvider.overrideWithValue(client),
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

  Future<void> run(String id) async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: id,
            name: const Value('Run'),
            startedAt: t0,
            distanceMeters: const Value(300),
            elapsedMs: const Value(100000),
            sportType: const Value('run'),
          ),
        );
    for (var i = 0; i <= 100; i++) {
      await db
          .into(db.gpsPoints)
          .insert(
            GpsPointsCompanion.insert(
              activityId: id,
              sequence: i,
              lat: 12.97 + i * 3 / 111000,
              lon: 77.59,
              timestamp: t0.add(Duration(seconds: i)),
            ),
          );
    }
  }

  testWidgets('the activity page shows the weather when known', (tester) async {
    await tester.runAsync(() async {
      await run('r1');
      await container.read(weatherRepositoryProvider).fill('r1');
    });
    await pump(tester, const ActivityDetailScreen(activityId: 'r1'));
    final row = find.byKey(const Key('activity-weather'));
    await tester.scrollUntilVisible(
      row,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(
        of: row,
        matching: find.text('24° · feels 26° · Clear · 60% · 12 km/h'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('no weather, no row (and no lookup from the page)', (
    tester,
  ) async {
    await tester.runAsync(() => run('r1'));
    await pump(tester, const ActivityDetailScreen(activityId: 'r1'));
    await tester.scrollUntilVisible(
      find.text('Elevation'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('activity-weather')), findsNothing);
    expect(client.asked, isEmpty);
  });

  testWidgets('saving a recording looks up its weather', (tester) async {
    final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
    final rc = container.read(runControllerProvider);
    await tester.runAsync(() async {
      await rc.start(_Scripted(sim.straight(meters: 600)));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    rc.prepareToFinish();
    String? saved;
    await pump(
      tester,
      SaveActivityScreen.newRecording(onSaved: (id) => saved = id),
    );
    final save = find.byKey(const Key('save-button'));
    await tester.scrollUntilVisible(
      save,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await settle(tester);
    expect(saved, isNotNull);
    expect(client.asked, hasLength(1));
    final w = await tester.runAsync(
      () => container.read(weatherRepositoryProvider).get(saved!),
    );
    expect(w!.temperature, 24.4);
  });
}
