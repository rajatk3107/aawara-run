import 'dart:io';

import 'package:aawara_run/data/import/imported_activity.dart';
import 'package:aawara_run/data/import/strava_archive.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _header =
    'Activity ID,Activity Date,Activity Name,Activity Type,Activity Description,'
    'Elapsed Time,Distance,Filename,Elapsed Time,Moving Time,Distance,'
    'Calories,Media';

const _csv =
    '$_header\n'
    '111,"Nov 12, 2026, 1:45:03 AM",Morning Run,Run,"Easy, with ""strides""",'
    '2100,5.03,activities/111.gpx,2100.0,2052.0,5034.5,380.0,'
    'media/a.jpg|media/b.jpg\n'
    '222,"Oct 1, 2026, 11:05:00 PM",Gym,Weight Training,,3300,0,,3300.0,'
    '3300.0,0.0,250.0,\n'
    '333,"Jul 10, 2018, 1:11:20 AM",Old ride,Ride,,3600,20.1,'
    'activities/333.fit.gz,3600.0,3500.0,20100.0,,\n'
    '444,"Jan 2, 2020, 6:00:00 AM",Paddle,Kayaking,,600,1,,600.0,600.0,'
    '1000.0,,\n';

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('archive'));
  tearDown(() => root.deleteSync(recursive: true));

  String zip(Map<String, String> files) {
    final a = Archive();
    for (final e in files.entries) {
      a.addFile(ArchiveFile.string(e.key, e.value));
    }
    final path = p.join(root.path, 'export.zip');
    File(path).writeAsBytesSync(ZipEncoder().encode(a));
    return path;
  }

  void check(StravaArchive archive) {
    final e = archive.entries;
    expect(e.map((x) => x.externalId), [
      'strava:111',
      'strava:222',
      'strava:333',
      'strava:444',
    ]);
    final run = e.first;
    expect(run.name, 'Morning Run');
    expect(run.sport, SportType.run);
    expect(run.date, DateTime.utc(2026, 11, 12, 1, 45, 3));
    expect(run.description, 'Easy, with "strides"');
    expect(run.filePath, 'activities/111.gpx');
    expect(run.distanceMeters, 5034.5);
    expect(run.elapsed, const Duration(seconds: 2100));
    expect(run.moving, const Duration(seconds: 2052));
    expect(run.calories, 380);
    expect(run.media, ['media/a.jpg', 'media/b.jpg']);
    expect(e[1].sport, SportType.weightTraining);
    expect(e[1].filePath, isNull);
    expect(e[1].date, DateTime.utc(2026, 10, 1, 23, 5));
    expect(e[2].sport, SportType.ride);
    expect(e[3].sport, SportType.workout, reason: 'unknown sports');
    expect(archive.read('activities/111.gpx'), isNotNull);
    expect(archive.read('activities/missing.gpx'), isNull);
  }

  test('reads a Strava zip', () {
    final path = zip({
      'activities.csv': _csv,
      'activities/111.gpx': '<gpx/>',
      'media/a.jpg': 'jpg',
    });
    final archive = StravaArchive.open(path);
    check(archive);
    expect(String.fromCharCodes(archive.read('media/a.jpg')!), 'jpg');
    archive.close();
  });

  test('reads a zip whose files sit in one top folder', () {
    final archive = StravaArchive.open(
      zip({
        'export_1/activities.csv': _csv,
        'export_1/activities/111.gpx': '<gpx/>',
      }),
    );
    check(archive);
    archive.close();
  });

  test('reads an unzipped export folder', () {
    File(p.join(root.path, 'activities.csv')).writeAsStringSync(_csv);
    File(p.join(root.path, 'activities', '111.gpx'))
      ..createSync(recursive: true)
      ..writeAsStringSync('<gpx/>');
    check(StravaArchive.open(root.path));
  });

  test('reads strength totals that apps like Hevy report', () {
    File(p.join(root.path, 'activities.csv')).writeAsStringSync(
      'Activity ID,Activity Date,Activity Name,Activity Type,'
      'Total Weight Lifted,Total Sets,Total Reps\n'
      '1,"Nov 28, 2026, 1:51:00 AM",Morning workout,Weight Training,'
      '3582.5,20.0,183.0\n'
      '2,"Nov 27, 2026, 2:09:00 AM",Morning Run,Run,,,\n',
    );
    final e = StravaArchive.open(root.path).entries;
    expect(e[0].weightKg, 3582.5);
    expect(e[0].sets, 20);
    expect(e[0].reps, 183);
    expect(e[0].hasStrength, isTrue);
    expect(e[1].weightKg, isNull);
    expect(e[1].sets, isNull);
    expect(e[1].hasStrength, isFalse);
  });

  test('a zip without activities.csv is refused', () {
    expect(
      () => StravaArchive.open(zip({'readme.txt': 'hi'})),
      throwsA(isA<ImportFormatException>()),
    );
  });

  test('a file that is not a zip is refused', () {
    final junk = File(p.join(root.path, 'x.zip'))..writeAsStringSync('nope');
    expect(
      () => StravaArchive.open(junk.path),
      throwsA(isA<ImportFormatException>()),
    );
  });
}
