import 'dart:async';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/device/health_sync.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/presentation/screens/save_activity_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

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

class _Health implements HealthSync {
  final written = <HealthActivity>[];
  @override
  Future<bool> requestAccess() async => true;
  @override
  Future<bool> writeActivity(HealthActivity a) async {
    written.add(a);
    return true;
  }

  @override
  Future<List<(DateTime, int)>> heartRate(DateTime from, DateTime to) async =>
      const [];
}

void main() {
  late AppDatabase db;
  late _Health health;
  late ProviderContainer container;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    health = _Health();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        healthSyncProvider.overrideWithValue(health),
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

  RunController run() => container.read(runControllerProvider);

  Future<void> recordAndSave(WidgetTester tester, {required bool send}) async {
    await tester.runAsync(() async {
      await SettingsRepository(db).save(RunSettings(healthConnectWrite: send));
      await run().start(_Scripted(sim.straight(meters: 1500)));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    run().prepareToFinish();
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: SaveActivityScreen.newRecording(onSaved: (_) {}),
        ),
      ),
    );
    await settle(tester);
    await tester.enterText(find.byKey(const Key('title-field')), 'Lake loop');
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
  }

  testWidgets('a saved run goes to Health Connect when that is on', (
    tester,
  ) async {
    await recordAndSave(tester, send: true);
    expect(health.written, hasLength(1));
    final a = health.written.single;
    expect(a.name, 'Lake loop');
    expect(a.sport, SportType.run);
    expect(a.meters, greaterThan(1400));
    expect(a.end.isAfter(a.start), isTrue);
  });

  testWidgets('nothing is sent when it is off', (tester) async {
    await recordAndSave(tester, send: false);
    expect(health.written, isEmpty);
  });
}
