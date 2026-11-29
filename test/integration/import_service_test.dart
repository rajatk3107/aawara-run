import 'dart:io';

import 'package:aawara_run/application/import_service.dart';
import 'package:aawara_run/application/records_service.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/import/strava_archive.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/fit_writer.dart';
import '../support/sim_route.dart';

final _sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
final _runStart = DateTime.utc(2026, 11, 12, 1, 45, 3);

String _gpx(List<GpsPoint> pts) =>
    '''<?xml version="1.0"?>
<gpx version="1.1" xmlns="http://www.topografix.com/GPX/1/1"><trk><type>running</type><trkseg>
${pts.map((p) => '<trkpt lat="${p.lat}" lon="${p.lon}"><ele>900</ele><time>${p.timestamp.toUtc().toIso8601String()}</time></trkpt>').join('\n')}
</trkseg></trk></gpx>''';

List<int> _fitRide() {
  final start = DateTime.utc(2026, 10, 3, 6);
  final pts = _sim.straight(
    meters: 3000,
    paceSecondsPerKm: 150,
    startAt: start,
  );
  final w = FitWriter()
    ..define(0, 20, [(253, 4, 0x86), (0, 4, 0x85), (1, 4, 0x85)]);
  for (final pt in pts) {
    w.data(0, [
      FitWriter.ts(pt.timestamp.toUtc()),
      FitWriter.semi(pt.lat),
      FitWriter.semi(pt.lon),
    ]);
  }
  w
    ..define(1, 18, [(5, 1, 0x00), (2, 4, 0x86)])
    ..data(1, [2, FitWriter.ts(start)]);
  return GZipEncoder().encode(w.build());
}

List<int> _tcxWalk() {
  final pts = _sim.straight(
    meters: 800,
    paceSecondsPerKm: 700,
    startAt: DateTime.utc(2026, 9, 1, 7),
  );
  final tps = pts
      .map(
        (p) =>
            '<Trackpoint><Time>${p.timestamp.toUtc().toIso8601String()}</Time>'
            '<Position><LatitudeDegrees>${p.lat}</LatitudeDegrees>'
            '<LongitudeDegrees>${p.lon}</LongitudeDegrees></Position></Trackpoint>',
      )
      .join();
  final xml =
      '<TrainingCenterDatabase><Activities><Activity Sport="Walking">'
      '<Id>${pts.first.timestamp.toUtc().toIso8601String()}</Id>'
      '<Lap><Track>$tps</Track></Lap></Activity></Activities></TrainingCenterDatabase>';
  return GZipEncoder().encode(xml.codeUnits);
}

const _header =
    'Activity ID,Activity Date,Activity Name,Activity Type,'
    'Activity Description,Elapsed Time,Filename,Moving Time,Distance,'
    'Calories,Media';

String _csv() =>
    '$_header\n'
    '1,"Nov 12, 2026, 1:45:03 AM",Morning Run,Run,Easy one,700,'
    'activities/1.gpx,690,2000,150,media/a.png\n'
    '2,"Oct 3, 2026, 6:00:00 AM",Ride out,Ride,,72,activities/2.fit.gz,'
    '72,3000,,\n'
    '3,"Sep 1, 2026, 7:00:00 AM",Walk,Walk,,560,activities/3.tcx.gz,'
    '560,800,,\n'
    '4,"Aug 20, 2026, 5:30:00 PM",Gym,Weight Training,,3300,,3300,0,250,\n'
    '5,"Aug 1, 2026, 7:00:00 AM",Broken,Run,,600,activities/5.fit.gz,'
    '600,1000,,\n';

void main() {
  late AppDatabase db;
  late Directory root;
  late ActivityRepository activities;
  late PhotoRepository photos;
  late ImportService service;
  late String zipPath;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    root = Directory.systemTemp.createTempSync('import');
    final docs = Directory(p.join(root.path, 'docs'))..createSync();
    activities = ActivityRepository(db);
    photos = PhotoRepository(db, docsDir: () async => docs);
    service = ImportService(
      activities: activities,
      photos: photos,
      tempDir: () async =>
          Directory(p.join(root.path, 'tmp'))..createSync(recursive: true),
    );
    final run = _sim.straight(
      meters: 2000,
      paceSecondsPerKm: 345,
      startAt: _runStart,
    );
    final archive = Archive()
      ..addFile(ArchiveFile.string('activities.csv', _csv()))
      ..addFile(ArchiveFile.string('activities/1.gpx', _gpx(run)))
      ..addFile(ArchiveFile.bytes('activities/2.fit.gz', _fitRide()))
      ..addFile(ArchiveFile.bytes('activities/3.tcx.gz', _tcxWalk()))
      ..addFile(
        ArchiveFile.bytes(
          'activities/5.fit.gz',
          GZipEncoder().encode('garbage'.codeUnits),
        ),
      )
      ..addFile(ArchiveFile.bytes('media/a.png', [1, 2, 3]));
    zipPath = p.join(root.path, 'export.zip');
    File(zipPath).writeAsBytesSync(ZipEncoder().encode(archive));
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<ActivityRow> byExternal(String id) => (db.select(
    db.activities,
  )..where((a) => a.externalId.equals(id))).getSingle();

  test('the preview counts activities, sports, dates and duplicates', () async {
    final preview = await service.previewArchive(StravaArchive.open(zipPath));
    expect(preview.total, 5);
    expect(preview.duplicates, 0);
    expect(preview.withoutGps, 1);
    expect(preview.first, DateTime.utc(2026, 8, 1, 7));
    expect(preview.last, _runStart);
    expect(preview.bySport[SportType.run], 2);
  });

  test('an archive imports routes, splits, totals and photos', () async {
    final archive = StravaArchive.open(zipPath);
    final steps = <int>[];
    final result = await service.importArchive(
      archive,
      onProgress: (done, total) => steps.add(done),
    );
    archive.close();
    expect((result.imported, result.skipped, result.failed), (4, 0, 1));
    expect(steps.last, 5);

    final run = await byExternal('strava:1');
    expect(run.source, 'imported');
    expect(run.name, 'Morning Run');
    expect(run.description, 'Easy one');
    expect(run.sportType, 'run');
    expect(run.distanceMeters, closeTo(2000, 30));
    expect(run.isManual, isFalse);
    expect(run.startedAt.isAtSameMomentAs(_runStart), isTrue);
    expect(await activities.splitsFor(run.id), hasLength(2));
    expect(await photos.photosFor(run.id), hasLength(1));

    final ride = await byExternal('strava:2');
    expect(ride.sportType, 'ride');
    expect(ride.distanceMeters, closeTo(3000, 40));
    expect((await byExternal('strava:3')).sportType, 'walk');

    final gym = await byExternal('strava:4');
    expect(gym.isManual, isTrue);
    expect(gym.sportType, 'weight_training');
    expect(gym.movingMs, 3300 * 1000);
    expect(gym.calories, 250);
  });

  test('importing the same archive again adds nothing', () async {
    await service.importArchive(StravaArchive.open(zipPath));
    final again = await service.importArchive(StravaArchive.open(zipPath));
    expect(again.imported, 0);
    expect(again.skipped, 4);
    expect(await db.select(db.activities).get(), hasLength(4));
  });

  test('a run already recorded here at the same time is skipped', () async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: 'mine',
            startedAt: _runStart.add(const Duration(minutes: 1)),
            elapsedMs: const Value(700000),
            sportType: const Value('run'),
          ),
        );
    final preview = await service.previewArchive(StravaArchive.open(zipPath));
    expect(preview.duplicates, 1);
    final result = await service.importArchive(StravaArchive.open(zipPath));
    expect(result.skipped, 1);
    expect(
      (await db.select(db.activities).get()).where(
        (a) => a.externalId == 'strava:1',
      ),
      isEmpty,
    );
  });

  test(
    'the same run twice in one archive counts once, in preview and import',
    () async {
      final twice = Archive()
        ..addFile(
          ArchiveFile.string(
            'activities.csv',
            '$_header\n'
                '1,"Nov 12, 2026, 1:45:03 AM",Morning Run,Run,,700,,690,2000,,\n'
                '9,"Nov 12, 2026, 1:45:30 AM",Morning Run,Run,,700,,690,2000,,\n',
          ),
        );
      final path = p.join(root.path, 'twice.zip');
      File(path).writeAsBytesSync(ZipEncoder().encode(twice));
      final preview = await service.previewArchive(StravaArchive.open(path));
      expect(preview.duplicates, 1);
      final result = await service.importArchive(StravaArchive.open(path));
      expect(result.imported, 1);
      expect(result.skipped, preview.duplicates);
    },
  );

  test(
    'a duplicate can bring its notes and photos to the activity here',
    () async {
      // The WHOOP copy is already here; the Hevy copy has the exercise log
      // and two photos.
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'whoop',
              name: const Value('Morning Weight Training'),
              startedAt: DateTime.utc(2026, 11, 28, 1, 51, 46),
              elapsedMs: const Value(3315000),
              sportType: const Value('weight_training'),
              description: const Value('11.1 Strain'),
            ),
          );
      final hevy = Archive()
        ..addFile(
          ArchiveFile.string(
            'activities.csv',
            '$_header\n'
                '7,"Nov 28, 2026, 1:51:25 AM",Morning workout,Weight Training,'
                '"Logged with hevyapp.com\n\nBench: 3 x 10",3803,,3803,0,,'
                'media/h1.jpg|media/h2.jpg\n',
          ),
        )
        ..addFile(ArchiveFile.bytes('media/h1.jpg', [1, 2, 3]))
        ..addFile(ArchiveFile.bytes('media/h2.jpg', [4, 5, 6]));
      final path = p.join(root.path, 'hevy.zip');
      File(path).writeAsBytesSync(ZipEncoder().encode(hevy));

      final preview = await service.previewArchive(StravaArchive.open(path));
      expect(preview.mergeable, 1);
      final result = await service.importArchive(
        StravaArchive.open(path),
        mergeDuplicates: true,
      );
      expect(result.imported, 0);
      expect(result.merged, 1);
      final rows = await db.select(db.activities).get();
      expect(rows, hasLength(1));
      expect(
        rows.single.description,
        '11.1 Strain\n\nLogged with hevyapp.com\n\nBench: 3 x 10',
      );
      expect(await photos.photosFor('whoop'), hasLength(2));

      // Again: remembered, so nothing is added twice.
      final again = await service.importArchive(
        StravaArchive.open(path),
        mergeDuplicates: true,
      );
      expect(again.merged, 0);
      expect(await photos.photosFor('whoop'), hasLength(2));
      expect(
        (await service.previewArchive(StravaArchive.open(path))).mergeable,
        0,
      );
    },
  );

  String strengthZip(String name, {required bool withTotals}) {
    final csv =
        'Activity ID,Activity Date,Activity Name,Activity Type,'
        'Elapsed Time,Moving Time,Distance,Total Weight Lifted,Total Sets,'
        'Total Reps\n'
        '4,"Aug 20, 2026, 5:30:00 PM",Gym,Weight Training,3300,3300,0,'
        '${withTotals ? '3582.5,20,183' : ',,'}\n';
    final path = p.join(root.path, name);
    File(path).writeAsBytesSync(
      ZipEncoder().encode(
        Archive()..addFile(ArchiveFile.string('activities.csv', csv)),
      ),
    );
    return path;
  }

  test('strength totals are kept with the workout', () async {
    await service.importArchive(
      StravaArchive.open(strengthZip('s.zip', withTotals: true)),
    );
    final gym = await byExternal('strava:4');
    expect(gym.totalWeightKg, 3582.5);
    expect(gym.totalSets, 20);
    expect(gym.totalReps, 183);
  });

  test('importing again fills in totals an earlier import lacked', () async {
    await service.importArchive(
      StravaArchive.open(strengthZip('old.zip', withTotals: false)),
    );
    expect((await byExternal('strava:4')).totalSets, isNull);

    final again = await service.importArchive(
      StravaArchive.open(strengthZip('new.zip', withTotals: true)),
    );
    expect(again.imported, 0);
    expect(await db.select(db.activities).get(), hasLength(1));
    final gym = await byExternal('strava:4');
    expect(gym.totalWeightKg, 3582.5);
    expect(gym.totalSets, 20);
    expect(gym.totalReps, 183);
  });

  test('importing again never overwrites totals already here', () async {
    await service.importArchive(
      StravaArchive.open(strengthZip('s.zip', withTotals: true)),
    );
    final gym = await byExternal('strava:4');
    await activities.setStrength(gym.id, sets: 22, overwrite: true);
    await service.importArchive(
      StravaArchive.open(strengthZip('s2.zip', withTotals: true)),
    );
    expect((await byExternal('strava:4')).totalSets, 22);
  });

  test('without the option a duplicate is just skipped', () async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: 'mine',
            startedAt: _runStart.add(const Duration(minutes: 1)),
            elapsedMs: const Value(700000),
            sportType: const Value('run'),
          ),
        );
    final result = await service.importArchive(StravaArchive.open(zipPath));
    expect(result.merged, 0);
    expect(await photos.photosFor('mine'), isEmpty);
  });

  test('cancelling keeps what was already imported', () async {
    var n = 0;
    final result = await service.importArchive(
      StravaArchive.open(zipPath),
      onProgress: (_, _) => n++,
      isCancelled: () => n >= 1,
    );
    expect(result.cancelled, isTrue);
    expect(result.imported, 1);
    expect(await db.select(db.activities).get(), hasLength(1));
  });

  test('imported runs count toward records', () async {
    await service.importArchive(StravaArchive.open(zipPath));
    final prs = PrRepository(db);
    await RecordsService(activities: activities, prs: prs).rebuildAll();
    final labels = (await prs.all()).map((r) => r.label);
    expect(labels, contains('1K'));
  });

  test('a single GPX file imports once', () async {
    final run = _sim.straight(
      meters: 1500,
      paceSecondsPerKm: 330,
      startAt: DateTime.utc(2026, 7, 7, 6),
    );
    final file = File(p.join(root.path, 'Lunch Run.gpx'))
      ..writeAsStringSync(_gpx(run));
    final id = await service.importFile(file.path);
    expect(id, isNotNull);
    final row = await activities.activityById(id!);
    expect(row!.source, 'imported');
    expect(row.externalId, startsWith('file:'));
    expect(row.name, 'Lunch Run');
    expect(await service.importFile(file.path), isNull);
  });
}
