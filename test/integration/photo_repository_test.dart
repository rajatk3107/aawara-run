import 'dart:io';

import 'package:aawara_run/application/records_service.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late AppDatabase db;
  late Directory root;
  late Directory docs;
  late PhotoRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    root = Directory.systemTemp.createTempSync('photos');
    docs = Directory(p.join(root.path, 'docs'))..createSync();
    repo = PhotoRepository(db, docsDir: () async => docs);
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<void> activity(String id, DateTime at) => db
      .into(db.activities)
      .insert(
        ActivitiesCompanion.insert(
          id: id,
          name: Value('Run $id'),
          startedAt: at,
        ),
      );

  String source(String name, List<int> bytes) =>
      (File(p.join(root.path, name))..writeAsBytesSync(bytes)).path;

  test(
    'addPhotos copies the files under photos/<activity>/ in order',
    () async {
      await activity('a1', DateTime(2026, 11, 3));
      final added = await repo.addPhotos('a1', [
        source('one.JPG', [1]),
        source('two.png', [2]),
      ]);
      expect(added, hasLength(2));
      for (final ph in added) {
        expect(p.isWithin(p.join(docs.path, 'photos', 'a1'), ph.path), isTrue);
      }
      expect(p.extension(added[0].path), '.jpg');
      expect(p.extension(added[1].path), '.png');
      final stored = await repo.photosFor('a1');
      expect(stored.map((x) => File(x.path).readAsBytesSync().single), [1, 2]);
      final row = await db.select(db.activityPhotos).get();
      expect(row.first.path, startsWith('photos/a1/'));
    },
  );

  test('delete removes the row and the file', () async {
    await activity('a1', DateTime(2026, 11, 3));
    final added = await repo.addPhotos('a1', [
      source('one.jpg', [1]),
    ]);
    await repo.delete(added.single.id);
    expect(await repo.photosFor('a1'), isEmpty);
    expect(File(added.single.path).existsSync(), isFalse);
  });

  test('deleting an activity deletes its photo files', () async {
    await activity('a1', DateTime(2026, 11, 3));
    await repo.addPhotos('a1', [
      source('one.jpg', [1]),
    ]);
    final service = RecordsService(
      activities: ActivityRepository(db),
      prs: PrRepository(db),
      photos: repo,
    );
    await service.deleteActivity('a1');
    expect(Directory(p.join(docs.path, 'photos', 'a1')).existsSync(), isFalse);
    expect(await db.select(db.activityPhotos).get(), isEmpty);
  });

  test('watchAll lists the newest activity first', () async {
    await activity('old', DateTime(2026, 10, 1));
    await activity('new', DateTime(2026, 11, 20));
    await repo.addPhotos('old', [
      source('o.jpg', [1]),
    ]);
    await repo.addPhotos('new', [
      source('n1.jpg', [2]),
      source('n2.jpg', [3]),
    ]);
    final all = await repo.watchAll().first;
    expect(all.map((x) => x.photo.activityId), ['new', 'new', 'old']);
    expect(all.first.activityName, 'Run new');
    expect(all.first.startedAt, DateTime(2026, 11, 20));
  });

  test('watchFor updates when a photo is added', () async {
    await activity('a1', DateTime(2026, 11, 3));
    final seen = <int>[];
    final sub = repo.watchFor('a1').listen((l) => seen.add(l.length));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await repo.addPhotos('a1', [
      source('one.jpg', [1]),
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await sub.cancel();
    expect(seen.first, 0);
    expect(seen.last, 1);
  });
}
