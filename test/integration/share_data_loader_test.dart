import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/application/share_data_loader.dart';
import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/repositories/profile_repository.dart';
import 'package:aawara_run/data/voice/voice_announcer.dart';
import 'package:aawara_run/domain/engines/muscle_map.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _Src implements LocationSource {
  final _c = StreamController<GpsPoint>.broadcast();
  @override
  Stream<GpsPoint> get stream => _c.stream;
  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
  Future<void> feed(List<GpsPoint> pts) async {
    for (final p in pts) {
      _c.add(p);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

class _Silent extends VoiceAnnouncer {
  @override
  Future<void> configure({required bool enabled}) async {}
  @override
  Future<void> speak(String text) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  late ProfileRepository profiles;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    profiles = ProfileRepository(db);
  });
  tearDown(() => db.close());

  test(
    'a recorded run gives a trimmed route, splits, PRs and the athlete',
    () async {
      await profiles.save(const Profile(displayName: 'Rajat'));
      final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
      final c = RunController(
        activities: activities,
        prs: PrRepository(db),
        voice: _Silent(),
      );
      final src = _Src();
      await c.start(src);
      await src.feed(sim.straight(meters: 2200, paceSecondsPerKm: 330));
      final id = (await c.finish(
        details: const ActivityDetails(
          name: 'Morning Run',
          sport: SportType.run,
          hideStartMeters: 300,
        ),
      ))!;

      final data = (await loadShareData(activities, profiles, id))!;
      expect(data.name, 'Morning Run');
      expect(data.athleteName, 'Rajat');
      expect(data.splits.length, 2);
      expect(data.prs.map((p) => p.label), containsAll(['1K', '2K']));
      expect(data.isManual, isFalse);
      expect(data.hasTrack, isTrue);
      expect(data.track, hasLength(data.route.length));
      expect(data.track.first.cumulativeMeters, greaterThanOrEqualTo(300));

      // Nothing of the first 300 m may appear: every visible point is at
      // least ~300 m from where the run began.
      for (final p in data.route) {
        expect(
          Geo.distance(sim.startLat, sim.startLon, p.$1, p.$2),
          greaterThan(290),
        );
      }
    },
  );

  test('a manual activity has no route and no splits', () async {
    final id = await activities.saveManual(
      details: const ActivityDetails(name: 'Treadmill', sport: SportType.run),
      startedAt: DateTime(2026, 11, 2, 7),
      duration: const Duration(minutes: 30),
      distanceMeters: 5000,
    );
    final data = (await loadShareData(activities, profiles, id))!;
    expect(data.isManual, isTrue);
    expect(data.hasTrack, isFalse);
    expect(data.route, isEmpty);
    expect(data.splits, isEmpty);
    expect(data.distanceMeters, 5000);
  });

  test('a Hevy workout without stored totals gets them from its log', () async {
    final id = await activities.saveManual(
      details: const ActivityDetails(
        name: 'Morning workout',
        sport: SportType.weightTraining,
        description:
            'Logged with hevyapp.com\n\nBand Pullaparts\n'
            'Set 1: 10 reps\n\nDeadlift (Barbell)\nSet 1: 100 kg x 5\n'
            'Set 2: 120 kg x 2\n',
      ),
      startedAt: DateTime(2026, 11, 28, 7, 21),
      duration: const Duration(minutes: 63),
    );
    final d = (await loadShareData(activities, profiles, id))!;
    expect(d.weightKg, 740);
    expect(d.sets, 3);
    expect(d.reps, 17);
    expect(d.exercises, hasLength(2));
    expect(d.workedMuscles, isNotEmpty);
  });

  test('stored totals win over the log, and a bare session is guessed '
      'from its name', () async {
    final id = await activities.saveManual(
      details: const ActivityDetails(
        name: 'Chest',
        sport: SportType.weightTraining,
      ),
      startedAt: DateTime(2026, 11, 27, 7, 14),
      duration: const Duration(minutes: 24),
    );
    await activities.setStrength(id, weightKg: 675, sets: 5, reps: 44);
    final d = (await loadShareData(activities, profiles, id))!;
    expect(d.weightKg, 675);
    expect(d.sets, 5);
    expect(d.exercises, isEmpty);
    expect(d.workedMuscles.keys, contains(Muscle.chest));
  });

  test('an unknown id gives null', () async {
    expect(await loadShareData(activities, profiles, 'nope'), isNull);
  });

  test('elevations are sampled from the altitudes, at most 80', () {
    final pts = [
      for (var i = 0; i < 500; i++)
        TrackPoint(
          point: GpsPoint(
            lat: 12.97,
            lon: 77.59,
            timestamp: DateTime(2026, 11, 1, 7, 0, i),
            altitude: i.isEven ? 900.0 + i : null,
          ),
          cumulativeMeters: i * 10.0,
          elapsed: Duration(seconds: i),
          moving: Duration(seconds: i),
        ),
    ];
    final e = sampleElevations(pts);
    expect(e.length, lessThanOrEqualTo(80));
    expect(e.first, 900);
    expect(e.last, greaterThan(1300));
    expect(sampleElevations(const []), isEmpty);
  });
}
