import 'dart:io';

import 'package:aawara_run/application/import_service.dart';
import 'package:aawara_run/application/merge_service.dart';
import 'package:aawara_run/application/records_service.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/repositories/segment_repository.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/sim_route.dart';

void main() {
  late AppDatabase db;
  late Directory root;
  late ActivityRepository activities;
  late PhotoRepository photos;
  late ImportService importer;
  late MergeService merger;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
  final t0 = DateTime(2026, 11, 27, 7);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    root = Directory.systemTemp.createTempSync('merge');
    final docs = Directory(p.join(root.path, 'docs'))..createSync();
    activities = ActivityRepository(db);
    photos = PhotoRepository(db, docsDir: () async => docs);
    final segments = SegmentRepository(db, activities);
    importer = ImportService(
      activities: activities,
      photos: photos,
      tempDir: () async => root,
      segments: segments,
    );
    merger = MergeService(
      activities: activities,
      photos: photos,
      records: RecordsService(
        activities: activities,
        prs: PrRepository(db),
        photos: photos,
      ),
      segments: segments,
    );
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  /// Imports [meters] from [start] at 6:00/km, a fix every [every] s.
  /// A [copy] is the same effort recorded elsewhere: imported as a ride
  /// (the import skips duplicates of the same sport) and then made a run.
  Future<String> run(
    String name,
    DateTime start,
    double meters, {
    int every = 2,
    double bearing = 0,
    bool copy = false,
  }) async {
    final pts = sim.straight(
      meters: meters,
      paceSecondsPerKm: 360,
      startAt: start,
      sampleSeconds: every,
      bearingDegrees: bearing,
    );
    final gpx =
        '<gpx><trk><name>$name</name>${copy ? '<type>cycling</type>' : ''}<trkseg>${pts.map((q) => '<trkpt lat="${q.lat}" lon="${q.lon}"><time>${q.timestamp.toUtc().toIso8601String()}</time></trkpt>').join()}</trkseg></trk></gpx>';
    final f = File(p.join(root.path, '$name.gpx'))..writeAsStringSync(gpx);
    final id = (await importer.importFile(f.path))!;
    if (copy) {
      await activities.updateDetails(
        id,
        ActivityDetails(name: name, sport: SportType.run),
      );
    }
    return id;
  }

  Future<int> count() async => (await db.select(db.activities).get()).length;

  test('a run and its copy become one, with the best of both', () async {
    final phone = await run('phone', t0, 5000, every: 1);
    final copy = await run(
      'strava',
      t0.add(const Duration(seconds: 30)),
      4950,
      every: 4,
      copy: true,
    );
    final n = (await activities.heartRatesFor(phone)).length;
    await activities.setHeartRates(phone, [for (var i = 0; i < n; i++) 150]);
    await activities.updateDetails(
      copy,
      const ActivityDetails(
        name: 'Strava name',
        sport: SportType.run,
        description: 'Felt strong',
        privateNotes: 'new shoes',
      ),
    );
    final shot = File(p.join(root.path, 'shot.png'))..writeAsBytesSync([1, 2]);
    await photos.addPhotos(copy, [shot.path]);

    await merger.merge(phone, [copy]);

    expect(await count(), 1);
    expect(await activities.activityById(copy), isNull);
    expect((await activities.heartRatesFor(phone)).whereType<int>().length, n);
    expect((await activities.pointsFor(phone)).length, n);
    final d = (await activities.detailsFor(phone))!;
    expect(d.name, isNot('Strava name')); // the one you started from
    expect(d.description, 'Felt strong');
    expect(d.privateNotes, 'new shoes');
    final pics = await photos.photosFor(phone);
    expect(pics, hasLength(1));
    expect(File(pics.single.path).existsSync(), isTrue);
    expect(pics.single.path, contains(phone));
  });

  test('two halves join into one run that now has a 5K', () async {
    final a = await run('first', t0, 2600);
    final firstEnd = (await activities.activityById(a))!.endedAt!;
    final b = await run(
      'second',
      firstEnd.add(const Duration(minutes: 4)),
      2600,
    );
    await merger.merge(a, [b]);
    final row = (await activities.activityById(a))!;
    expect(row.distanceMeters, closeTo(5200, 30));
    expect(row.movingMs, lessThan(const Duration(minutes: 33).inMilliseconds));
    expect(
      row.elapsedMs,
      greaterThan(const Duration(minutes: 35).inMilliseconds),
    );
    final efforts = await activities.bestEffortsFor(a);
    expect(efforts.map((e) => e.distanceMeters), contains(5000));
  });

  test('details combine: text from all, gear from whichever has it', () async {
    final a = await run('a', t0, 1000);
    final b = await run(
      'b',
      t0.add(const Duration(seconds: 20)),
      1000,
      copy: true,
    );
    final c = await run(
      'c',
      t0.add(const Duration(seconds: 40)),
      1000,
      copy: true,
    );
    await activities.updateDetails(
      a,
      const ActivityDetails(
        name: 'Mine',
        sport: SportType.run,
        description: 'Track session',
      ),
    );
    await activities.updateDetails(
      b,
      const ActivityDetails(
        name: 'B',
        sport: SportType.run,
        description: 'Track session',
        perceivedEffort: 7,
      ),
    );
    await activities.updateDetails(
      c,
      const ActivityDetails(
        name: 'C',
        sport: SportType.run,
        description: 'Windy',
      ),
    );
    await merger.merge(a, [b, c]);
    final d = (await activities.detailsFor(a))!;
    expect(d.name, 'Mine');
    expect(d.description, 'Track session\n\nWindy');
    expect(d.perceivedEffort, 7);
    expect(await count(), 1);
  });

  test('candidates are within a day, nearest first', () async {
    final me = await run('me', t0, 500);
    final near = await run('near', t0.add(const Duration(hours: 2)), 500);
    final nearer = await run(
      'nearer',
      t0.add(const Duration(minutes: 30)),
      500,
    );
    await run('far', t0.add(const Duration(days: 3)), 500);
    final list = await activities.mergeCandidates(me);
    expect(list.map((r) => r.id), [nearer, near]);
  });

  test('merging needs at least two activities', () async {
    final a = await run('a', t0, 500);
    expect(() => merger.merge(a, const []), throwsArgumentError);
    expect(() => merger.merge(a, [a]), throwsArgumentError);
  });

  test('a merged-away file does not come back when imported again', () async {
    final a = await run('a', t0, 1000);
    final b = await run(
      'b',
      t0.add(const Duration(seconds: 20)),
      1000,
      copy: true,
    );
    await merger.merge(a, [b]);
    final again = await importer.importFile(p.join(root.path, 'b.gpx'));
    expect(again, isNull);
    expect(await count(), 1);
  });
}
