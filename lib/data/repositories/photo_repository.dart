import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../domain/models/activity_photo.dart';
import '../database/app_database.dart';

/// Photos on activities. Files are copied into
/// `<documents>/photos/<activityId>/` and rows store that relative path.
class PhotoRepository {
  PhotoRepository(this._db, {required this.docsDir});

  final AppDatabase _db;
  final Future<Directory> Function() docsDir;
  static const _uuid = Uuid();

  Future<String> _root() async => (await docsDir()).path;

  /// Copies [sourcePaths] in and returns the new photos in the same order.
  Future<List<ActivityPhoto>> addPhotos(
    String activityId,
    List<String> sourcePaths,
  ) async {
    if (sourcePaths.isEmpty) return const [];
    final root = await _root();
    final existing = await (_db.select(
      _db.activityPhotos,
    )..where((t) => t.activityId.equals(activityId))).get();
    var order = existing.fold<int>(
      -1,
      (m, r) => r.sortOrder > m ? r.sortOrder : m,
    );
    final now = DateTime.now();
    final added = <ActivityPhoto>[];
    for (final source in sourcePaths) {
      final id = _uuid.v4();
      final ext = p.extension(source).toLowerCase();
      final rel = p.posix.join(
        'photos',
        activityId,
        '$id${ext.isEmpty ? '.jpg' : ext}',
      );
      final dest = File(p.join(root, p.joinAll(p.posix.split(rel))));
      await dest.parent.create(recursive: true);
      await File(source).copy(dest.path);
      order++;
      await _db
          .into(_db.activityPhotos)
          .insert(
            ActivityPhotosCompanion.insert(
              id: id,
              activityId: activityId,
              path: rel,
              addedAt: now,
              sortOrder: Value(order),
            ),
          );
      added.add(
        ActivityPhoto(
          id: id,
          activityId: activityId,
          path: dest.path,
          addedAt: now,
        ),
      );
    }
    return added;
  }

  SimpleSelectStatement<$ActivityPhotosTable, ActivityPhotoRow> _forActivity(
    String activityId,
  ) => _db.select(_db.activityPhotos)
    ..where((t) => t.activityId.equals(activityId))
    ..orderBy([
      (t) => OrderingTerm(expression: t.sortOrder),
      (t) => OrderingTerm(expression: t.addedAt),
    ]);

  Future<List<ActivityPhoto>> photosFor(String activityId) async {
    final root = await _root();
    return [
      for (final r in await _forActivity(activityId).get()) _map(r, root),
    ];
  }

  Stream<List<ActivityPhoto>> watchFor(String activityId) =>
      _forActivity(activityId).watch().asyncMap((rows) async {
        final root = await _root();
        return [for (final r in rows) _map(r, root)];
      });

  /// Every photo, newest activity first.
  Stream<List<PhotoWithActivity>> watchAll() {
    final query =
        _db.select(_db.activityPhotos).join([
          innerJoin(
            _db.activities,
            _db.activities.id.equalsExp(_db.activityPhotos.activityId),
          ),
        ])..orderBy([
          OrderingTerm.desc(_db.activities.startedAt),
          OrderingTerm.asc(_db.activityPhotos.sortOrder),
          OrderingTerm.asc(_db.activityPhotos.addedAt),
        ]);
    return query.watch().asyncMap((rows) async {
      final root = await _root();
      return [
        for (final r in rows)
          PhotoWithActivity(
            photo: _map(r.readTable(_db.activityPhotos), root),
            activityName: r.readTable(_db.activities).name,
            startedAt: r.readTable(_db.activities).startedAt,
          ),
      ];
    });
  }

  Future<void> delete(String photoId) async {
    final row = await (_db.select(
      _db.activityPhotos,
    )..where((t) => t.id.equals(photoId))).getSingleOrNull();
    if (row == null) return;
    await (_db.delete(
      _db.activityPhotos,
    )..where((t) => t.id.equals(photoId))).go();
    final file = File(_absolute(row.path, await _root()));
    if (await file.exists()) await file.delete();
  }

  /// Moves every photo of [fromId] (rows and files) to [toId], after the
  /// photos it already has.
  Future<void> moveAll(String fromId, String toId) async {
    final moving =
        await (_db.select(_db.activityPhotos)
              ..where((t) => t.activityId.equals(fromId))
              ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
            .get();
    if (moving.isEmpty) return;
    final root = await _root();
    final existing = await (_db.select(
      _db.activityPhotos,
    )..where((t) => t.activityId.equals(toId))).get();
    var order = existing.fold<int>(
      -1,
      (m, r) => r.sortOrder > m ? r.sortOrder : m,
    );
    for (final r in moving) {
      final rel = p.posix.join('photos', toId, p.posix.basename(r.path));
      final from = File(_absolute(r.path, root));
      final to = File(_absolute(rel, root));
      if (await from.exists()) {
        await to.parent.create(recursive: true);
        try {
          await from.rename(to.path);
        } on FileSystemException {
          await from.copy(to.path);
          await from.delete();
        }
      }
      order++;
      await (_db.update(
        _db.activityPhotos,
      )..where((t) => t.id.equals(r.id))).write(
        ActivityPhotosCompanion(
          activityId: Value(toId),
          path: Value(rel),
          sortOrder: Value(order),
        ),
      );
    }
  }

  /// Removes the activity's photo folder (rows go with the activity).
  Future<void> deleteFilesFor(String activityId) async {
    final dir = Directory(p.join(await _root(), 'photos', activityId));
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  String _absolute(String rel, String root) =>
      p.join(root, p.joinAll(p.posix.split(rel)));

  ActivityPhoto _map(ActivityPhotoRow r, String root) => ActivityPhoto(
    id: r.id,
    activityId: r.activityId,
    path: _absolute(r.path, root),
    addedAt: r.addedAt,
  );
}
