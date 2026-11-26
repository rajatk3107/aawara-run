import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

void main() {
  late AppDatabase db;
  late ActivityRepository repo;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  Future<void> addActivity(String id, List<GpsPoint> pts,
      {DateTime? at, String sport = 'run'}) async {
    await db.into(db.activities).insert(ActivitiesCompanion.insert(
          id: id,
          name: Value('Run $id'),
          startedAt: at ?? DateTime(2026, 11, 1),
          sportType: Value(sport),
        ));
    for (var i = 0; i < pts.length; i++) {
      final p = pts[i];
      await db.into(db.gpsPoints).insert(GpsPointsCompanion.insert(
            activityId: id,
            sequence: i,
            lat: p.lat,
            lon: p.lon,
            timestamp: p.timestamp,
          ));
    }
  }

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ActivityRepository(db);
  });
  tearDown(() => db.close());

  test('allTracks skips activities with fewer than 2 points', () async {
    await addActivity('manual', const []);
    await addActivity('one', [sim.straight(meters: 10).first]);
    await addActivity('full', sim.straight(meters: 1000));
    final tracks = await repo.allTracks();
    expect(tracks.map((t) => t.activityId), ['full']);
  });

  test('allTracks downsamples, keeps endpoints, and maps the sport', () async {
    final pts = sim.straight(meters: 1000, paceSecondsPerKm: 1000);
    await addActivity('a', pts, sport: 'trail_run');
    final t = (await repo.allTracks()).single;
    expect(t.points.length, lessThan(pts.length ~/ 5));
    expect(t.points.first.lat, closeTo(pts.first.lat, 1e-9));
    expect(t.points.last.lat, closeTo(pts.last.lat, 1e-9));
    expect(t.sport, SportType.trailRun);
    expect(t.name, 'Run a');
  });

  test('allTracks is ordered oldest first', () async {
    await addActivity('new', sim.straight(meters: 200),
        at: DateTime(2026, 11, 20));
    await addActivity('old', sim.straight(meters: 200),
        at: DateTime(2026, 1, 5));
    expect((await repo.allTracks()).map((t) => t.activityId), ['old', 'new']);
  });
}
