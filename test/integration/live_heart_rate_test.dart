import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/device/heart_rate_sensor.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _Source implements LocationSource {
  final _c = StreamController<GpsPoint>.broadcast();
  @override
  Stream<GpsPoint> get stream => _c.stream;
  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
  Future<void> feed(List<GpsPoint> points) async {
    for (final p in points) {
      _c.add(p);
    }
    await Future<void>.delayed(const Duration(milliseconds: 40));
  }
}

class _Sensor implements HeartRateSensor {
  final bpm = StreamController<int?>.broadcast();
  String? connected;
  bool disconnected = false;
  @override
  Future<bool> ensurePermission() async => true;
  @override
  Stream<HrDevice> scan() => const Stream.empty();
  @override
  Future<void> stopScan() async {}
  @override
  Stream<int?> connect(String deviceId) {
    connected = deviceId;
    return bpm.stream;
  }

  @override
  Future<void> disconnect() async => disconnected = true;
}

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
  });
  tearDown(() => db.close());

  test('a paired sensor tags each point and shows live', () async {
    final sensor = _Sensor();
    final c = RunController(
      activities: activities,
      prs: PrRepository(db),
      settings: const RunSettings(hrSensorId: 'AA:BB'),
      heartRate: sensor,
    );
    final src = _Source();
    await c.start(src);
    expect(sensor.connected, 'AA:BB');
    final pts = sim.straight(meters: 600, paceSecondsPerKm: 330);
    sensor.bpm.add(141);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await src.feed(pts.take(50).toList());
    expect(c.stats.heartRate, 141);
    sensor.bpm.add(null); // the sensor dropped out
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await src.feed(pts.skip(50).toList());
    expect(c.stats.heartRate, isNull);

    final id = (await c.finish(
      details: const ActivityDetails(name: 'HR', sport: SportType.run),
    ))!;
    final hr = await activities.heartRatesFor(id);
    expect(hr.whereType<int>(), isNotEmpty);
    expect(hr.whereType<int>().toSet(), {141});
    expect(hr.last, isNull);
    expect((await activities.activityById(id))!.avgHeartRate, 141);
    expect(sensor.disconnected, isTrue);
  });

  test('without a paired sensor nothing connects', () async {
    final sensor = _Sensor();
    final c = RunController(
      activities: activities,
      prs: PrRepository(db),
      heartRate: sensor,
    );
    await c.start(_Source());
    expect(sensor.connected, isNull);
    expect(c.stats.heartRate, isNull);
    await c.discard();
  });
}
