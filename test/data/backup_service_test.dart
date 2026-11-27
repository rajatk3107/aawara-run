import 'dart:convert';
import 'dart:io';

import 'package:aawara_run/data/backup/backup_service.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../generated_migrations/schema.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('backup'));
  tearDown(() => root.deleteSync(recursive: true));

  Directory dir(String name) =>
      Directory(p.join(root.path, name))..createSync(recursive: true);

  AppDatabase memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

  BackupService serviceFor(AppDatabase db, Directory docs) => BackupService(
    db: db,
    docsDir: () async => docs,
    tempDir: () async => dir('tmp-${docs.path.hashCode}'),
    clock: () => DateTime(2026, 11, 27, 9, 30),
  );

  Future<void> seed(AppDatabase db, String id, {int points = 3}) async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: id,
            name: Value('Run $id'),
            startedAt: DateTime(2026, 11, 3, 7),
            distanceMeters: const Value(5030),
          ),
        );
    for (var i = 0; i < points; i++) {
      await db
          .into(db.gpsPoints)
          .insert(
            GpsPointsCompanion.insert(
              activityId: id,
              sequence: i,
              lat: 12.97 + i * 0.0001,
              lon: 77.59,
              timestamp: DateTime(2026, 11, 3, 7, 0, i),
            ),
          );
    }
  }

  Future<void> putSetting(AppDatabase db, String key, String value) => db
      .into(db.userSettings)
      .insertOnConflictUpdate(
        UserSettingsCompanion.insert(key: key, value: value),
      );

  Future<String?> setting(AppDatabase db, String key) async =>
      (await (db.select(
        db.userSettings,
      )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  test('fileNameFor uses the date', () {
    expect(
      BackupService.fileNameFor(DateTime(2026, 11, 7)),
      'aawara-run-backup-2026-11-07.zip',
    );
  });

  test('create then restore into an empty database brings back activities, '
      'points, shoes, settings and the profile photo', () async {
    final docsA = dir('a');
    final src = memoryDb();
    await seed(src, 'r1', points: 5);
    await seed(src, 'r2');
    await src
        .into(src.gear)
        .insert(
          GearCompanion.insert(
            id: 'g1',
            name: 'Pegasus',
            createdAt: DateTime(2026, 1, 1),
          ),
        );
    await putSetting(src, 'use_miles', 'true');
    File(p.join(docsA.path, 'profile', 'me.jpg'))
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    await putSetting(
      src,
      'profile.photo',
      p.join(docsA.path, 'profile', 'me.jpg'),
    );

    final zip = await serviceFor(src, docsA).create();
    expect(p.basename(zip.path), 'aawara-run-backup-2026-11-27.zip');

    final dst = memoryDb();
    final info = await serviceFor(dst, docsA).restore(zip);
    expect(info.activityCount, 2);
    expect((await dst.select(dst.activities).get()).map((a) => a.id).toSet(), {
      'r1',
      'r2',
    });
    expect(await dst.select(dst.gpsPoints).get(), hasLength(8));
    expect((await dst.select(dst.gear).get()).single.name, 'Pegasus');
    expect(await setting(dst, 'use_miles'), 'true');
    expect(File(p.join(docsA.path, 'profile', 'me.jpg')).readAsBytesSync(), [
      1,
      2,
      3,
    ]);
    await src.close();
    await dst.close();
  });

  test('restore replaces what was there', () async {
    final docs = dir('docs');
    final src = memoryDb();
    await seed(src, 'keep');
    final zip = await serviceFor(src, docs).create();

    final live = memoryDb();
    await seed(live, 'old');
    File(p.join(docs.path, 'photos', 'old', 'x.jpg'))
      ..createSync(recursive: true)
      ..writeAsBytesSync([9]);
    await serviceFor(live, docs).restore(zip);
    expect((await live.select(live.activities).get()).map((a) => a.id), [
      'keep',
    ]);
    expect(
      File(p.join(docs.path, 'photos', 'old', 'x.jpg')).existsSync(),
      isFalse,
    );
    await src.close();
    await live.close();
  });

  test('the snapshot leaves out an in-progress session', () async {
    final docs = dir('docs');
    final src = memoryDb();
    await seed(src, 'r1');
    await putSetting(src, 'active_session', '{"id":"x"}');
    final zip = await serviceFor(src, docs).create();

    final dst = memoryDb();
    await serviceFor(dst, docs).restore(zip);
    expect(await setting(dst, 'active_session'), isNull);
    await src.close();
    await dst.close();
  });

  test('a file that is not a backup is rejected and nothing changes', () async {
    final docs = dir('docs');
    final live = memoryDb();
    await seed(live, 'mine');
    final junk = File(p.join(root.path, 'junk.zip'))
      ..writeAsStringSync('not a zip');
    final service = serviceFor(live, docs);
    await expectLater(
      service.restore(junk),
      throwsA(isA<BackupFormatException>()),
    );

    final otherZip = File(p.join(root.path, 'other.zip'))
      ..writeAsBytesSync(
        ZipEncoder().encode(
          Archive()..addFile(ArchiveFile.string('readme.txt', 'hi')),
        ),
      );
    await expectLater(
      service.inspect(otherZip),
      throwsA(isA<BackupFormatException>()),
    );
    expect((await live.select(live.activities).get()).single.id, 'mine');
    await live.close();
  });

  test('a backup from a newer schema is rejected', () async {
    final docs = dir('docs');
    final live = memoryDb();
    final manifest = jsonEncode({
      'format': 'aawara-run-backup',
      'version': 1,
      'schemaVersion': live.schemaVersion + 1,
      'createdAt': '2026-11-27T09:30:00.000Z',
      'activityCount': 0,
      'files': <String>[],
    });
    final zip = File(p.join(root.path, 'future.zip'))
      ..writeAsBytesSync(
        ZipEncoder().encode(
          Archive()
            ..addFile(ArchiveFile.string('manifest.json', manifest))
            ..addFile(ArchiveFile.bytes('aawara_run.sqlite', [0])),
        ),
      );
    await expectLater(
      serviceFor(live, docs).inspect(zip),
      throwsA(isA<BackupFormatException>()),
    );
    await live.close();
  });

  test(
    'the profile photo path is moved to this install\'s documents dir',
    () async {
      final docsA = dir('a');
      final docsB = dir('b');
      final src = memoryDb();
      File(p.join(docsA.path, 'profile', 'me.jpg'))
        ..createSync(recursive: true)
        ..writeAsBytesSync([7]);
      await putSetting(
        src,
        'profile.photo',
        p.join(docsA.path, 'profile', 'me.jpg'),
      );
      final zip = await serviceFor(src, docsA).create();

      final dst = memoryDb();
      await serviceFor(dst, docsB).restore(zip);
      final path = await setting(dst, 'profile.photo');
      expect(path, p.join(docsB.path, 'profile', 'me.jpg'));
      expect(File(path!).readAsBytesSync(), [7]);
      await src.close();
      await dst.close();
    },
  );

  test(
    'restoring records when the backup was made and inspect reads it',
    () async {
      final docs = dir('docs');
      final src = memoryDb();
      await seed(src, 'r1');
      final service = serviceFor(src, docs);
      final zip = await service.create();
      final info = await service.inspect(zip);
      expect(info.createdAt, DateTime(2026, 11, 27, 9, 30));
      expect(info.activityCount, 1);
      expect(info.schemaVersion, src.schemaVersion);

      final dst = memoryDb();
      await serviceFor(dst, docs).restore(zip);
      expect(
        await serviceFor(dst, docs).lastBackupAt(),
        DateTime(2026, 11, 27, 9, 30),
      );
      await src.close();
      await dst.close();
    },
  );

  test('markBackedUp and lastBackupAt round-trip', () async {
    final db = memoryDb();
    final service = serviceFor(db, dir('docs'));
    expect(await service.lastBackupAt(), isNull);
    await service.markBackedUp(DateTime(2026, 11, 20, 8));
    expect(await service.lastBackupAt(), DateTime(2026, 11, 20, 8));
    await db.close();
  });

  test('a backup made by an older schema restores into this one', () async {
    final v3 = await SchemaVerifier(GeneratedHelper()).schemaAt(3);
    v3.rawDatabase.execute(
      "INSERT INTO activities (id, name, started_at, distance_meters) "
      "VALUES ('old1', 'Old Run', 1767254400, 4000.0)",
    );
    final file = File(p.join(root.path, 'v3.sqlite'));
    v3.rawDatabase.execute('VACUUM INTO ?', [file.path]);
    final manifest = jsonEncode({
      'format': 'aawara-run-backup',
      'version': 1,
      'schemaVersion': 3,
      'createdAt': '2026-10-01T08:00:00.000',
      'activityCount': 1,
      'files': <String>[],
    });
    final zip = File(p.join(root.path, 'v3.zip'))
      ..writeAsBytesSync(
        ZipEncoder().encode(
          Archive()
            ..addFile(ArchiveFile.string('manifest.json', manifest))
            ..addFile(
              ArchiveFile.bytes('aawara_run.sqlite', file.readAsBytesSync()),
            ),
        ),
      );

    final live = memoryDb();
    await serviceFor(live, dir('docs')).restore(zip);
    final row = (await live.select(live.activities).get()).single;
    expect(row.name, 'Old Run');
    expect(row.sportType, 'run');
    expect(await live.select(live.activityPhotos).get(), isEmpty);
    await live.close();
  });
}
