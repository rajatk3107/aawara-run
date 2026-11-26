import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _ScriptedSource implements LocationSource {
  _ScriptedSource(this.points);
  final List<GpsPoint> points;
  final _controller = StreamController<GpsPoint>.broadcast();

  @override
  Stream<GpsPoint> get stream => _controller.stream;

  @override
  Future<void> start() async {
    for (final p in points) {
      _controller.add(p);
    }
  }

  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  late PrRepository prs;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    prs = PrRepository(db);
  });

  tearDown(() async => db.close());

  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  group('Session recovery', () {
    test('persists a snapshot while recording', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_ScriptedSource(sim.straight(meters: 1200)));
      await Future<void>.delayed(const Duration(milliseconds: 150));

      await controller.persistActiveSession();

      final snapshot = await activities.loadActiveSession();
      expect(snapshot, isNotNull);
      expect(snapshot!['id'], isA<String>());
      expect((snapshot['points'] as List).length, greaterThan(10));

      controller.dispose();
    });

    test('snapshot can be rebuilt into a full activity', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_ScriptedSource(sim.straight(meters: 1500)));
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await controller.persistActiveSession();
      controller.dispose();

      final snapshot = await activities.loadActiveSession();
      expect(snapshot, isNotNull);

      final points = (snapshot!['points'] as List)
          .map((e) => GpsPoint.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(points.length, greaterThan(10));
      expect(points.first.lat, closeTo(12.9716, 0.01));
    });

    test('finishing clears the snapshot', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_ScriptedSource(sim.straight(meters: 800)));
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await controller.persistActiveSession();
      expect(await activities.loadActiveSession(), isNotNull);

      await controller.finish();
      expect(await activities.loadActiveSession(), isNull);
      controller.dispose();
    });

    test('discarding clears the snapshot', () async {
      final controller = RunController(activities: activities, prs: prs);
      await controller.start(_ScriptedSource(sim.straight(meters: 800)));
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await controller.persistActiveSession();

      await controller.discard();
      expect(await activities.loadActiveSession(), isNull);
      controller.dispose();
    });
  });

  group('Custom PR distances', () {
    test('a custom distance produces a record', () async {
      final controller = RunController(
        activities: activities,
        prs: prs,
        settings: const RunSettings(customPrDistances: [400]),
      );
      await controller.start(_ScriptedSource(sim.straight(meters: 2000)));
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await controller.finish();
      controller.dispose();

      final best = await prs.bestTimes();
      expect(best.containsKey(400), isTrue);
      expect(best[400], closeTo(120, 12));
    });

    test('custom distances do not duplicate defaults', () async {
      final controller = RunController(
        activities: activities,
        prs: prs,
        settings: const RunSettings(customPrDistances: [1000, 400]),
      );
      await controller.start(_ScriptedSource(sim.straight(meters: 2000)));
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await controller.finish();
      controller.dispose();

      final records = await prs.all();
      final oneK = records.where((r) => r.distanceMeters == 1000).length;
      expect(oneK, 1);
    });
  });
}
