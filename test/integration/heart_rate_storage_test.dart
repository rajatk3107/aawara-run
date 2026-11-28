import 'dart:io';

import 'package:aawara_run/application/import_service.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/fit_writer.dart';
import '../support/sim_route.dart';

void main() {
  late AppDatabase db;
  late Directory root;
  late ActivityRepository activities;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    root = Directory.systemTemp.createTempSync('hr');
    activities = ActivityRepository(db);
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  test('heart rate from an imported FIT is kept on every point', () async {
    final start = DateTime.utc(2026, 11, 10, 6);
    final pts = sim.straight(
      meters: 1000,
      paceSecondsPerKm: 330,
      startAt: start,
    );
    final w = FitWriter()
      ..define(0, 20, [
        (253, 4, 0x86),
        (0, 4, 0x85),
        (1, 4, 0x85),
        (3, 1, 0x02),
      ]);
    for (final (i, pt) in pts.indexed) {
      w.data(0, [
        FitWriter.ts(pt.timestamp.toUtc()),
        FitWriter.semi(pt.lat),
        FitWriter.semi(pt.lon),
        i < 10 ? 0xFF : 140 + i % 20,
      ]);
    }
    final file = File(p.join(root.path, 'run.fit'))
      ..writeAsBytesSync(w.build());
    final service = ImportService(
      activities: activities,
      photos: PhotoRepository(db, docsDir: () async => root),
      tempDir: () async => root,
    );
    final id = (await service.importFile(file.path))!;

    final hr = await activities.heartRatesFor(id);
    expect(hr, hasLength(pts.length));
    expect(hr.take(10), everyElement(isNull));
    expect(hr[10], 150);
    final row = (await activities.activityById(id))!;
    expect(row.maxHeartRate, 159);
    expect(row.avgHeartRate, inInclusiveRange(148, 151));
  });

  test('an activity without heart rate has none', () async {
    final pts = sim.straight(meters: 500, paceSecondsPerKm: 330);
    final gpx =
        '<gpx><trk><trkseg>${pts.map((p) => '<trkpt lat="${p.lat}" lon="${p.lon}"><time>${p.timestamp.toUtc().toIso8601String()}</time></trkpt>').join()}</trkseg></trk></gpx>';
    final file = File(p.join(root.path, 'a.gpx'))..writeAsStringSync(gpx);
    final id = (await ImportService(
      activities: activities,
      photos: PhotoRepository(db, docsDir: () async => root),
      tempDir: () async => root,
    ).importFile(file.path))!;
    expect((await activities.heartRatesFor(id)).whereType<int>(), isEmpty);
    expect((await activities.activityById(id))!.avgHeartRate, isNull);
  });

  test('cropping keeps the heart rate of the points that stay', () async {
    final pts = sim.straight(meters: 1000, paceSecondsPerKm: 330);
    final gpx =
        '<gpx><trk><trkseg>${pts.map((p) => '<trkpt lat="${p.lat}" lon="${p.lon}"><time>${p.timestamp.toUtc().toIso8601String()}</time></trkpt>').join()}</trkseg></trk></gpx>';
    final file = File(p.join(root.path, 'c.gpx'))..writeAsStringSync(gpx);
    final id = (await ImportService(
      activities: activities,
      photos: PhotoRepository(db, docsDir: () async => root),
      tempDir: () async => root,
    ).importFile(file.path))!;
    final n = (await activities.heartRatesFor(id)).length;
    final hr = [for (var i = 0; i < n; i++) 100 + i % 50];
    await activities.setHeartRates(id, hr);

    await activities.cropActivity(id, startIndex: 10, endIndex: n - 11);

    final kept = hr.sublist(10, n - 10);
    expect(await activities.heartRatesFor(id), kept);
    final row = (await activities.activityById(id))!;
    expect(row.maxHeartRate, kept.reduce((a, b) => a > b ? a : b));
    expect(row.avgHeartRate, isNotNull);
  });
}
