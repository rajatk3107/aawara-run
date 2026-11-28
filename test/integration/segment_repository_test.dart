import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/segment_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  late SegmentRepository segments;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    segments = SegmentRepository(db, activities);
  });
  tearDown(() => db.close());

  /// The same 1 km straight line at [pace], stored as a recorded activity.
  Future<void> run(
    String id,
    DateTime at,
    double pace, {
    String sport = 'run',
  }) async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: id,
            name: Value('Run $id'),
            startedAt: at,
            sportType: Value(sport),
          ),
        );
    final pts = sim.straight(meters: 1000, paceSecondsPerKm: pace, startAt: at);
    var cum = 0.0;
    for (var i = 0; i < pts.length; i++) {
      if (i > 0) cum += pts[i - 1].distanceTo(pts[i]);
      await db
          .into(db.gpsPoints)
          .insert(
            GpsPointsCompanion.insert(
              activityId: id,
              sequence: i,
              lat: pts[i].lat,
              lon: pts[i].lon,
              timestamp: pts[i].timestamp,
              cumulativeMeters: Value(cum),
              movingMs: Value(pts[i].timestamp.difference(at).inMilliseconds),
            ),
          );
    }
  }

  test('create takes a stretch of a run, thinned and measured', () async {
    await run('a', DateTime(2026, 11, 1, 7), 300);
    final pts = await activities.trackPointsFor('a');
    final third = pts.length ~/ 3;
    final seg = await segments.create(
      name: 'Middle bit',
      activityId: 'a',
      startIndex: third,
      endIndex: third * 2,
    );
    expect(seg.name, 'Middle bit');
    expect(seg.meters, closeTo(333, 15));
    expect(seg.points.length, lessThan(third));
    expect((await segments.all()).single.id, seg.id);
  });

  test('a stretch under 100 m is refused', () async {
    await run('a', DateTime(2026, 11, 1, 7), 300);
    expect(
      () => segments.create(
        name: 'Tiny',
        activityId: 'a',
        startIndex: 10,
        endIndex: 20,
      ),
      throwsArgumentError,
    );
  });

  test('matching every run ranks them; rides are left out', () async {
    await run('slow', DateTime(2026, 11, 1, 7), 400);
    await run('fast', DateTime(2026, 11, 2, 7), 300);
    await run('ride', DateTime(2026, 11, 3, 7), 150, sport: 'ride');
    final pts = await activities.trackPointsFor('slow');
    final seg = await segments.create(
      name: 'Straight',
      activityId: 'slow',
      startIndex: 20,
      endIndex: pts.length - 20,
    );
    final found = await segments.matchAll(seg);
    expect(found, 2);
    final board = await segments.efforts(seg.id);
    expect(board.map((e) => e.activityId), ['fast', 'slow']);
    expect(board.map((e) => e.rank), [1, 2]);
    final mine = await segments.effortsFor('slow');
    expect(mine.single.rank, 2);
    expect(mine.single.total, 2);
    expect(mine.single.segment.name, 'Straight');
  });

  test('matching an activity again replaces its efforts', () async {
    await run('a', DateTime(2026, 11, 1, 7), 300);
    final pts = await activities.trackPointsFor('a');
    final seg = await segments.create(
      name: 'S',
      activityId: 'a',
      startIndex: 20,
      endIndex: pts.length - 20,
    );
    await segments.matchAll(seg);
    await segments.matchActivity('a');
    await segments.matchActivity('a');
    expect(await segments.efforts(seg.id), hasLength(1));
  });

  test('deleting the activity or the segment removes efforts', () async {
    await run('a', DateTime(2026, 11, 1, 7), 300);
    await run('b', DateTime(2026, 11, 2, 7), 310);
    final pts = await activities.trackPointsFor('a');
    final seg = await segments.create(
      name: 'S',
      activityId: 'a',
      startIndex: 20,
      endIndex: pts.length - 20,
    );
    await segments.matchAll(seg);
    await activities.delete('b');
    expect(await segments.efforts(seg.id), hasLength(1));
    await segments.delete(seg.id);
    expect(await db.select(db.segmentEfforts).get(), isEmpty);
    expect(await segments.all(), isEmpty);
  });
}
