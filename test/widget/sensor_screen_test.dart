import 'dart:async';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/device/heart_rate_sensor.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/presentation/screens/sensor_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Sensor implements HeartRateSensor {
  bool allow = true;
  final found = StreamController<HrDevice>.broadcast();
  final bpm = StreamController<int?>.broadcast();
  String? connected;
  @override
  Future<bool> ensurePermission() async => allow;
  @override
  Stream<HrDevice> scan() => found.stream;
  @override
  Future<void> stopScan() async {}
  @override
  Stream<int?> connect(String deviceId) {
    connected = deviceId;
    return bpm.stream;
  }

  @override
  Future<void> disconnect() async {}
}

void main() {
  late AppDatabase db;
  late _Sensor sensor;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sensor = _Sensor();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        heartRateSensorProvider.overrideWithValue(sensor),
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
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
  }

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark(), home: const SensorScreen()),
      ),
    );
    await settle(tester);
  }

  testWidgets('finding and pairing a sensor saves it and shows live bpm', (
    tester,
  ) async {
    await pump(tester);
    expect(find.textContaining('Broadcast heart rate'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sensor-scan')));
    await settle(tester);
    sensor.found.add(const HrDevice('AA:BB', 'WHOOP 4A2', -60));
    await settle(tester);
    await tester.tap(find.byKey(const Key('sensor-device-AA:BB')));
    await settle(tester);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.hrSensorId, 'AA:BB');
    expect(saved.hrSensorName, 'WHOOP 4A2');
    expect(sensor.connected, 'AA:BB');
    sensor.bpm.add(128);
    await settle(tester);
    expect(find.text('128'), findsOneWidget);
  });

  testWidgets('a refused permission is explained', (tester) async {
    sensor.allow = false;
    await pump(tester);
    await tester.tap(find.byKey(const Key('sensor-scan')));
    await settle(tester);
    expect(find.textContaining('Bluetooth permission'), findsOneWidget);
  });

  testWidgets('forget removes the paired sensor', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(
        db,
      ).save(const RunSettings(hrSensorId: 'AA:BB', hrSensorName: 'Strap')),
    );
    await pump(tester);
    expect(find.text('Strap'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sensor-forget')));
    await settle(tester);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.hrSensorId, isNull);
  });
}
