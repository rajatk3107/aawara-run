import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/gear_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/voice/voice_announcer.dart';
import 'package:aawara_run/domain/models/activity.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

/// A source the test feeds in phases, so pauses can be interleaved.
class _PhasedSource implements LocationSource {
  final _controller = StreamController<GpsPoint>.broadcast();

  @override
  Stream<GpsPoint> get stream => _controller.stream;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  Future<void> feed(List<GpsPoint> points) async {
    for (final p in points) {
      _controller.add(p);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// Records what would have been spoken.
class _FakeVoice extends VoiceAnnouncer {
  final spoken = <String>[];
  final milestones = <Milestone>[];
  bool _on = false;

  @override
  bool get enabled => _on;

  @override
  Future<void> configure({required bool enabled}) async => _on = enabled;

  @override
  Future<void> speak(String text) async {
    if (_on) spoken.add(text);
  }

  @override
  Future<void> announceMilestone(Milestone milestone,
      {bool useMiles = false}) async {
    if (_on) milestones.add(milestone);
  }

  @override
  Future<void> announceLoop(Loop loop) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  late PrRepository prs;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    prs = PrRepository(db);
  });
  tearDown(() => db.close());

  RunController controller(
          {RunSettings settings = const RunSettings(), VoiceAnnouncer? voice}) =>
      RunController(
        activities: activities,
        prs: prs,
        settings: settings,
        voice: voice ?? _FakeVoice(),
      );

  /// [seconds] fixes at one spot, 1 s apart, starting after [after].
  List<GpsPoint> standStill(GpsPoint after, int seconds) => [
        for (var i = 1; i <= seconds; i++)
          GpsPoint(
            lat: after.lat,
            lon: after.lon,
            timestamp: after.timestamp.add(Duration(seconds: i)),
            accuracy: 5,
          ),
      ];

  List<GpsPoint> runOn(GpsPoint from, double meters) =>
      SimRoute(startLat: from.lat, startLon: from.lon)
          .straight(meters: meters, startAt: from.timestamp);

  test('ride recording saves sport ride and creates no best efforts or PRs',
      () async {
    final c = controller();
    final src = _PhasedSource();
    await c.start(src, sport: SportType.ride);
    expect(c.sport, SportType.ride);
    expect(c.stats.sport, SportType.ride);
    await src.feed(sim.straight(meters: 3000, paceSecondsPerKm: 150));
    final id = await c.finish();
    final row = await activities.activityById(id!);
    expect(row!.sportType, 'ride');
    expect(await activities.bestEffortsFor(id), isEmpty);
    expect(await prs.all(), isEmpty);
  });

  test('finish with details persists every field', () async {
    final shoe = await GearRepository(db).addShoe(name: 'Racers');
    final c = controller();
    final src = _PhasedSource();
    await c.start(src);
    await src.feed(sim.straight(meters: 1200));
    final id = await c.finish(
      details: ActivityDetails(
        name: 'Track session',
        sport: SportType.run,
        description: 'windy',
        privateNotes: 'felt good',
        tag: ActivityTag.workout,
        perceivedEffort: 7,
        gearId: shoe,
        hideStartMeters: 200,
        hideEndMeters: 100,
      ),
    );
    final d = (await activities.detailsFor(id!))!;
    expect(d.name, 'Track session');
    expect(d.description, 'windy');
    expect(d.privateNotes, 'felt good');
    expect(d.tag, ActivityTag.workout);
    expect(d.perceivedEffort, 7);
    expect(d.gearId, shoe);
    expect(d.hideStartMeters, 200);
    expect(d.hideEndMeters, 100);
    expect(await activities.bestEffortsFor(id), isNotEmpty);
  });

  test('changing the sport to walk at save time skips running records',
      () async {
    final c = controller();
    final src = _PhasedSource();
    await c.start(src);
    await src.feed(sim.straight(meters: 1200));
    final id = await c.finish(
        details: const ActivityDetails(name: '', sport: SportType.walk));
    expect((await activities.activityById(id!))!.sportType, 'walk');
    expect(await activities.bestEffortsFor(id), isEmpty);
  });

  test('blank name uses the sport-aware default', () async {
    final c = controller();
    final src = _PhasedSource();
    await c.start(src, sport: SportType.ride);
    await src.feed(sim.straight(meters: 500, paceSecondsPerKm: 150));
    final id = await c.finish(
        details: const ActivityDetails(name: '   ', sport: SportType.ride));
    final name = (await activities.activityById(id!))!.name;
    expect(name, matches(RegExp(r'^(Morning|Midday|Afternoon|Evening|Night) Ride$')));
  });

  test('calories use the weight passed to finish', () async {
    Future<int> caloriesFor(double kg) async {
      final c = controller();
      final src = _PhasedSource();
      await c.start(src);
      await src.feed(sim.straight(meters: 2000));
      final id = await c.finish(weightKg: kg);
      return (await activities.activityById(id!))!.calories;
    }

    expect(await caloriesFor(100), greaterThan(await caloriesFor(50)));
  });

  test('prepareToFinish pauses but keeps recording and the recovery snapshot',
      () async {
    final c = controller();
    final src = _PhasedSource();
    await c.start(src);
    await src.feed(sim.straight(meters: 600));
    c.prepareToFinish();
    expect(c.isRecording, isTrue);
    expect(c.isPaused, isTrue);
    expect(c.isAwaitingSave, isTrue);
    await c.persistActiveSession();
    expect(await activities.loadActiveSession(), isNotNull);
    c.resume();
    expect(c.isAwaitingSave, isFalse);
    expect(c.isPaused, isFalse);
    await c.discard();
  });

  test('auto-pause pauses on a stop and resumes on movement', () async {
    final c = controller(settings: const RunSettings(autoPauseRun: true));
    final src = _PhasedSource();
    await c.start(src);
    final run = sim.straight(meters: 300);
    await src.feed(run);
    final stop = standStill(run.last, 10);
    await src.feed(stop);
    expect(c.isAutoPaused, isTrue);
    expect(c.stats.isAutoPaused, isTrue);
    expect(c.isPaused, isTrue);
    await src.feed(runOn(stop.last, 200));
    expect(c.isAutoPaused, isFalse);
    expect(c.isPaused, isFalse);
    expect(c.stats.distanceMeters, greaterThan(450));
    await c.discard();
  });

  test('a manual pause during auto-pause is not auto-resumed', () async {
    final c = controller(settings: const RunSettings(autoPauseRun: true));
    final src = _PhasedSource();
    await c.start(src);
    final run = sim.straight(meters: 300);
    await src.feed(run);
    final stop = standStill(run.last, 10);
    await src.feed(stop);
    expect(c.isAutoPaused, isTrue);
    c.pause();
    expect(c.isAutoPaused, isFalse);
    expect(c.isPaused, isTrue);
    await src.feed(runOn(stop.last, 200));
    expect(c.isPaused, isTrue, reason: 'manual pause must win');
    await c.discard();
  });

  test('auto-pause stays off for runs by default', () async {
    final c = controller();
    final src = _PhasedSource();
    await c.start(src);
    final run = sim.straight(meters: 300);
    await src.feed(run);
    await src.feed(standStill(run.last, 10));
    expect(c.isAutoPaused, isFalse);
    expect(c.isPaused, isFalse);
    await c.discard();
  });

  test('voice speaks start, distance cues and finish; no duplicate km speech',
      () async {
    final voice = _FakeVoice();
    final c = controller(
      settings: const RunSettings(voiceAnnouncements: true),
      voice: voice,
    );
    final src = _PhasedSource();
    await c.start(src);
    await src.feed(sim.straight(meters: 2200));
    await c.finish();
    expect(voice.spoken.first, 'Activity started');
    expect(voice.spoken.where((s) => s.startsWith('1 kilometre.')).length, 1);
    expect(voice.spoken.where((s) => s.startsWith('2 kilometres.')).length, 1);
    expect(voice.spoken.last, 'Activity finished');
    expect(voice.milestones.every((m) => m.isPersonalRecord), isTrue);
  });

  test('pressing Finish does not announce "Activity paused"', () async {
    final voice = _FakeVoice();
    final c = controller(
      settings: const RunSettings(voiceAnnouncements: true),
      voice: voice,
    );
    final src = _PhasedSource();
    await c.start(src);
    await src.feed(sim.straight(meters: 400));
    c.prepareToFinish();
    expect(voice.spoken, isNot(contains('Activity paused')));
    c.pause();
    expect(voice.spoken, isNot(contains('Activity paused')),
        reason: 'already stopped for the Save screen');
    await c.finish();
    expect(voice.spoken.last, 'Activity finished');
  });

  test('invalid details are rejected and the run can still be saved',
      () async {
    final c = controller();
    final src = _PhasedSource();
    await c.start(src);
    await src.feed(sim.straight(meters: 400));
    await expectLater(
      c.finish(
          details: const ActivityDetails(
              name: 'x', sport: SportType.run, perceivedEffort: 11)),
      throwsArgumentError,
    );
    expect(c.isRecording, isTrue);
    final id = await c.finish(
        details: const ActivityDetails(name: 'Fine', sport: SportType.run));
    expect(id, isNotNull);
  });

  test('a ride shows its current speed, not the average', () async {
    final c = controller();
    final src = _PhasedSource();
    await c.start(src, sport: SportType.ride);
    final slow = sim.straight(meters: 1500, paceSecondsPerKm: 240); // 15 km/h
    await src.feed(slow);
    final fast = SimRoute(startLat: slow.last.lat, startLon: slow.last.lon)
        .straight(
            meters: 600,
            paceSecondsPerKm: 120, // 30 km/h
            startAt: slow.last.timestamp.add(const Duration(seconds: 1)));
    await src.feed(fast.skip(1).toList());
    expect(c.stats.currentSpeedKmh, closeTo(30, 3));
    final avgKmh = 3600 / c.stats.avgPaceSecondsPerKm;
    expect(c.stats.currentSpeedKmh, greaterThan(avgKmh + 5));
    await c.discard();
  });
}
