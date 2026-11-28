import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/route_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late RouteRepository repo;
  var clock = DateTime(2026, 11, 28, 7);
  const lat0 = 12.9716, lon0 = 77.5946;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = DateTime(2026, 11, 28, 7);
    repo = RouteRepository(
      db,
      now: () => clock = clock.add(const Duration(minutes: 1)),
    );
  });
  tearDown(() => db.close());

  final line = [
    for (var m = 0; m <= 500; m++) Geo.offset(lat0, lon0, m.toDouble(), 0),
  ];

  test('create thins to about every 10 m and measures', () async {
    final r = await repo.create('River path', line, gain: 12);
    expect(r.meters, closeTo(500, 1));
    expect(r.points.length, inInclusiveRange(45, 52));
    expect(r.points.first, line.first);
    expect(r.points.last, line.last);
    expect(r.gain, 12);
    expect(r.elevations, isNull);
    final back = (await repo.byId(r.id))!;
    expect(back.name, 'River path');
    expect(back.points, r.points);
  });

  test('newest first, rename and delete', () async {
    final a = await repo.create('A', line);
    final b = await repo.create('B', line);
    expect((await repo.all()).map((r) => r.id), [b.id, a.id]);
    await repo.rename(a.id, 'Morning loop');
    expect((await repo.byId(a.id))!.name, 'Morning loop');
    await repo.delete(b.id);
    expect((await repo.all()).map((r) => r.name), ['Morning loop']);
  });

  test('an activity becomes a route with its own heights and climb', () async {
    final t0 = DateTime(2026, 11, 20, 7);
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: 'a1',
            name: const Value('Hill reps'),
            startedAt: t0,
            distanceMeters: const Value(300),
            elevationGain: const Value(33),
          ),
        );
    for (var i = 0; i <= 300; i++) {
      final (lat, lon) = Geo.offset(lat0, lon0, i.toDouble(), 0);
      await db
          .into(db.gpsPoints)
          .insert(
            GpsPointsCompanion.insert(
              activityId: 'a1',
              sequence: i,
              lat: lat,
              lon: lon,
              altitude: Value(900.0 + i / 10),
              timestamp: t0.add(Duration(seconds: i)),
            ),
          );
    }
    final r = await repo.fromActivity('a1', 'Hill route');
    expect(r.name, 'Hill route');
    expect(r.sourceActivityId, 'a1');
    expect(r.meters, closeTo(300, 2));
    expect(r.gain, 33);
    expect(r.elevations, hasLength(r.points.length));
    expect(r.elevations!.last, closeTo(930, 0.01));

    // The route outlives the activity it came from.
    await (db.delete(db.activities)..where((t) => t.id.equals('a1'))).go();
    expect(await repo.byId(r.id), isNotNull);
  });

  test('an activity without a track cannot become a route', () async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: 'm',
            name: const Value('Treadmill'),
            startedAt: clock,
          ),
        );
    expect(() => repo.fromActivity('m', 'x'), throwsStateError);
  });
}
