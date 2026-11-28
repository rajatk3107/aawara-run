import 'dart:async';

import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/voice/voice_announcer.dart';
import 'package:aawara_run/domain/models/activity.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/saved_route.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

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
    await Future<void>.delayed(const Duration(milliseconds: 60));
  }
}

class _Voice extends VoiceAnnouncer {
  final spoken = <String>[];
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
  Future<void> announceMilestone(Milestone m, {bool useMiles = false}) async {}
  @override
  Future<void> announceLoop(Loop loop) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late _Voice voice;
  const lat0 = 12.9716, lon0 = 77.5946;
  final t0 = DateTime(2026, 11, 28, 7);

  // 1 km due north.
  final route = SavedRoute(
    id: 'r',
    name: 'Lake path',
    meters: 1000,
    points: [
      for (var m = 0; m <= 1000; m += 10)
        Geo.offset(lat0, lon0, m.toDouble(), 0),
    ],
    createdAt: t0,
  );

  /// A fix [north] / [east] metres from the start, [s] seconds in.
  GpsPoint at(double north, double east, int s) {
    final (lat, lon) = Geo.offset(lat0, lon0, north, east);
    return GpsPoint(
      lat: lat,
      lon: lon,
      timestamp: t0.add(Duration(seconds: s)),
      accuracy: 5,
      speed: 3,
    );
  }

  /// Runs north at 3 m/s from [from] to [to] metres, starting at second [s].
  List<GpsPoint> north(double from, double to, int s, {double east = 0}) => [
    for (var i = 0; from + i * 3 <= to; i++) at(from + i * 3, east, s + i),
  ];

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    voice = _Voice();
  });
  tearDown(() => db.close());

  RunController controller() => RunController(
    activities: ActivityRepository(db),
    prs: PrRepository(db),
    settings: const RunSettings(
      voiceAnnouncements: true,
      announceStatus: false,
      audioCueIntervalMeters: 0,
      milestoneNotifications: false,
    ),
    voice: voice,
  );

  test('running the whole route says only that it is complete', () async {
    final c = controller();
    final src = _Source();
    await c.start(src);
    final pts = north(0, 1000, 0);
    await src.feed(pts.take(1).toList());
    c.followRoute(route);
    expect(c.stats.route!.name, 'Lake path');
    expect(c.stats.route!.remaining, closeTo(1000, 5));
    await src.feed(pts.skip(1).toList());
    expect(voice.spoken, ['Route complete']);
    expect(c.stats.route!.finished, isTrue);
    expect(c.stats.route!.remaining, closeTo(0, 5));
    await c.discard();
  });

  test('a detour is called out, and so is getting back', () async {
    final c = controller();
    final src = _Source();
    await c.start(src);
    c.followRoute(route);
    final out = north(0, 300, 0);
    var s = out.length;
    final away = [
      for (var e = 3.0; e <= 99; e += 3) at(300, e, s++), // east to 99 m
      for (var i = 0; i < 15; i++) at(300, 99, s++), // stand there
      for (var e = 96.0; e >= 0; e -= 3) at(300, e, s++), // and back
    ];
    await src.feed([...out, ...away, ...north(303, 500, s)]);
    expect(voice.spoken, ['Off route', 'Back on route']);
    expect(c.stats.route!.offRoute, isFalse);
    expect(c.stats.route!.remaining, closeTo(500, 10));
    await c.discard();
  });

  test('while paused, being away from the route says nothing', () async {
    final c = controller();
    final src = _Source();
    await c.start(src);
    c.followRoute(route);
    final out = north(0, 300, 0);
    var s = out.length;
    await src.feed(out);
    c.pause(announce: false);
    await src.feed([
      for (var e = 3.0; e <= 150; e += 3) at(300, e, s++),
      for (var e = 147.0; e >= 0; e -= 3) at(300, e, s++),
    ]);
    c.resume();
    await src.feed(north(303, 400, s));
    expect(voice.spoken, isEmpty);
    await c.discard();
  });

  test('finishing before the end saves as usual', () async {
    final c = controller();
    final src = _Source();
    await c.start(src);
    c.followRoute(route);
    await src.feed(north(0, 400, 0));
    final id = await c.finish(
      details: const ActivityDetails(name: 'Half way', sport: SportType.run),
    );
    expect(id, isNotNull);
    expect(voice.spoken, isEmpty);
    expect(c.stats.route, isNull);
  });

  test('nothing to follow without a recording', () {
    final c = controller();
    c.followRoute(route);
    expect(c.stats.route, isNull);
  });
}
