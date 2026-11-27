import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sql;

import '../database/app_database.dart';

/// What a backup file says about itself.
class BackupInfo {
  const BackupInfo({
    required this.createdAt,
    required this.schemaVersion,
    required this.activityCount,
    required this.files,
  });

  final DateTime createdAt;
  final int schemaVersion;
  final int activityCount;

  /// Paths relative to the documents dir, e.g. `profile/me.jpg`.
  final List<String> files;
}

/// The file is not a backup this app can restore. [message] is shown as is.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Writes everything the app stores into one zip and restores it.
///
/// The zip holds `manifest.json`, a consistent copy of the database made
/// with `VACUUM INTO`, and the files under [backedUpDirs] in the documents
/// dir. Restore is all-or-nothing: rows are swapped inside one transaction,
/// and files are only moved into place once that has committed.
class BackupService {
  BackupService({
    required this.db,
    required this.docsDir,
    required this.tempDir,
    this.clock = DateTime.now,
  });

  final AppDatabase db;
  final Future<Directory> Function() docsDir;
  final Future<Directory> Function() tempDir;
  final DateTime Function() clock;

  static const format = 'aawara-run-backup';
  static const formatVersion = 1;
  static const _dbEntry = 'aawara_run.sqlite';
  static const _manifestEntry = 'manifest.json';
  static const _lastKey = 'backup.last';
  static const _sessionKey = 'active_session';
  static const _photoKey = 'profile.photo';

  /// Folders under the documents dir that hold user files.
  static const backedUpDirs = ['profile', 'photos'];

  static String fileNameFor(DateTime d) =>
      'aawara-run-backup-${DateFormat('yyyy-MM-dd').format(d)}.zip';

  /// Builds the backup zip in the temp dir and returns it.
  Future<File> create() async {
    final docs = await docsDir();
    final work = Directory(p.join((await tempDir()).path, 'backup'));
    if (work.existsSync()) work.deleteSync(recursive: true);
    work.createSync(recursive: true);

    final snapshot = File(p.join(work.path, _dbEntry));
    await db.customStatement('VACUUM INTO ?', [snapshot.path]);
    final raw = sql.sqlite3.open(snapshot.path);
    int count;
    try {
      raw.execute('DELETE FROM user_settings WHERE key = ?', [_sessionKey]);
      count =
          raw.select('SELECT COUNT(*) AS n FROM activities').first['n'] as int;
    } finally {
      raw.dispose();
    }

    final files = <String>[];
    for (final name in backedUpDirs) {
      final d = Directory(p.join(docs.path, name));
      if (!d.existsSync()) continue;
      for (final f in d.listSync(recursive: true).whereType<File>()) {
        files.add(p.relative(f.path, from: docs.path));
      }
    }
    files.sort();

    final now = clock();
    final manifest = {
      'format': format,
      'version': formatVersion,
      'schemaVersion': db.schemaVersion,
      'createdAt': now.toIso8601String(),
      'activityCount': count,
      'files': files,
      'docsDir': docs.path,
    };

    final zip = File(p.join(work.path, fileNameFor(now)));
    final encoder = ZipFileEncoder()..create(zip.path);
    encoder.addArchiveFile(
      ArchiveFile.string(_manifestEntry, jsonEncode(manifest)),
    );
    await encoder.addFile(snapshot, _dbEntry);
    for (final rel in files) {
      await encoder.addFile(
        File(p.join(docs.path, rel)),
        'files/${p.posix.joinAll(p.split(rel))}',
      );
    }
    await encoder.close();
    snapshot.deleteSync();
    return zip;
  }

  /// Reads the manifest; throws [BackupFormatException] when the file is
  /// not a backup or comes from a newer app.
  Future<BackupInfo> inspect(File zip) async =>
      _withArchive(zip, (archive, manifest) => _infoFrom(manifest));

  /// Replaces every row and user file with the backup's.
  Future<BackupInfo> restore(File zip) async {
    final docs = await docsDir();
    final staging = Directory(
      p.join((await tempDir()).path, 'restore-staging'),
    );
    if (staging.existsSync()) staging.deleteSync(recursive: true);
    staging.createSync(recursive: true);

    try {
      final (info, oldDocs) = await _withArchive(zip, (archive, manifest) {
        for (final entry in archive) {
          if (!entry.isFile) continue;
          final String out;
          if (entry.name == _dbEntry) {
            out = p.join(staging.path, _dbEntry);
          } else if (entry.name.startsWith('files/')) {
            final rel = p.posix.normalize(entry.name.substring(6));
            if (rel.startsWith('..') || p.posix.isAbsolute(rel)) continue;
            out = p.join(staging.path, 'files', p.joinAll(p.posix.split(rel)));
          } else {
            continue;
          }
          final file = File(out)..parent.createSync(recursive: true);
          file.writeAsBytesSync(entry.readBytes() ?? const []);
        }
        return (_infoFrom(manifest), manifest['docsDir'] as String?);
      });

      final copy = File(p.join(staging.path, _dbEntry));
      if (!copy.existsSync()) {
        throw const BackupFormatException(
          "That file isn't an Aawara Run backup",
        );
      }
      // Opening it with the app's schema migrates an older backup.
      // A second AppDatabase on a different file is safe; skip drift's warning.
      final warn = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final migrated = AppDatabase.file(copy);
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = warn;
      try {
        await migrated.customSelect('SELECT 1').get();
      } finally {
        await migrated.close();
      }

      await _swapRows(copy, info, oldDocs, docs);
      _swapFiles(Directory(p.join(staging.path, 'files')), docs);
      return info;
    } finally {
      if (staging.existsSync()) staging.deleteSync(recursive: true);
    }
  }

  Future<DateTime?> lastBackupAt() async {
    final row = await (db.select(
      db.userSettings,
    )..where((s) => s.key.equals(_lastKey))).getSingleOrNull();
    return row == null ? null : DateTime.tryParse(row.value);
  }

  Future<void> markBackedUp(DateTime at) => db
      .into(db.userSettings)
      .insertOnConflictUpdate(
        UserSettingsCompanion.insert(
          key: _lastKey,
          value: at.toIso8601String(),
        ),
      );

  Future<void> _swapRows(
    File copy,
    BackupInfo info,
    String? oldDocs,
    Directory docs,
  ) async {
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await db.customStatement('ATTACH DATABASE ? AS backup', [copy.path]);
    try {
      await db.transaction(() async {
        for (final table in db.allTables) {
          final name = table.actualTableName;
          await db.customStatement('DELETE FROM "$name"');
          final theirs = {
            for (final r
                in await db
                    .customSelect('PRAGMA backup.table_info("$name")')
                    .get())
              r.read<String>('name'),
          };
          final cols = [
            for (final c in table.$columns)
              if (theirs.contains(c.name)) '"${c.name}"',
          ].join(', ');
          if (cols.isEmpty) continue;
          await db.customStatement(
            'INSERT INTO "$name" ($cols) SELECT $cols FROM backup."$name"',
          );
        }
        await (db.delete(
          db.userSettings,
        )..where((s) => s.key.equals(_sessionKey))).go();
        await _movePhotoPath(oldDocs, docs);
        await markBackedUp(info.createdAt);
      });
    } finally {
      await db.customStatement('DETACH DATABASE backup');
      await db.customStatement('PRAGMA foreign_keys = ON');
    }
    db.notifyUpdates({for (final t in db.allTables) TableUpdate.onTable(t)});
  }

  /// The profile photo is stored as an absolute path; point it at this
  /// install's documents dir.
  Future<void> _movePhotoPath(String? oldDocs, Directory docs) async {
    final row = await (db.select(
      db.userSettings,
    )..where((s) => s.key.equals(_photoKey))).getSingleOrNull();
    if (row == null) return;
    final old = row.value;
    final rel = oldDocs != null && p.isWithin(oldDocs, old)
        ? p.relative(old, from: oldDocs)
        : p.join('profile', p.basename(old));
    await db
        .into(db.userSettings)
        .insertOnConflictUpdate(
          UserSettingsCompanion.insert(
            key: _photoKey,
            value: p.join(docs.path, rel),
          ),
        );
  }

  void _swapFiles(Directory staged, Directory docs) {
    for (final name in backedUpDirs) {
      final live = Directory(p.join(docs.path, name));
      if (live.existsSync()) live.deleteSync(recursive: true);
      final incoming = Directory(p.join(staged.path, name));
      if (!incoming.existsSync()) continue;
      try {
        incoming.renameSync(live.path);
      } on FileSystemException {
        _copyDir(incoming, live);
      }
    }
  }

  void _copyDir(Directory from, Directory to) {
    for (final f in from.listSync(recursive: true).whereType<File>()) {
      final dest = File(p.join(to.path, p.relative(f.path, from: from.path)))
        ..parent.createSync(recursive: true);
      f.copySync(dest.path);
    }
  }

  Future<T> _withArchive<T>(
    File zip,
    T Function(Archive archive, Map<String, dynamic> manifest) use,
  ) async {
    const notOurs = BackupFormatException(
      "That file isn't an Aawara Run backup",
    );
    final input = InputFileStream(zip.path);
    try {
      final Archive archive;
      try {
        archive = ZipDecoder().decodeStream(input);
      } catch (_) {
        throw notOurs;
      }
      final entry = archive.findFile(_manifestEntry);
      if (entry == null || archive.findFile(_dbEntry) == null) throw notOurs;
      final Map<String, dynamic> manifest;
      try {
        manifest =
            jsonDecode(utf8.decode(entry.readBytes() ?? const []))
                as Map<String, dynamic>;
      } catch (_) {
        throw notOurs;
      }
      if (manifest['format'] != format ||
          manifest['version'] != formatVersion) {
        throw notOurs;
      }
      final schema = manifest['schemaVersion'];
      if (schema is! int || schema > db.schemaVersion) {
        throw const BackupFormatException(
          'This backup is from a newer version of Aawara Run. '
          'Update the app, then restore it.',
        );
      }
      return use(archive, manifest);
    } finally {
      await input.close();
    }
  }

  BackupInfo _infoFrom(Map<String, dynamic> m) => BackupInfo(
    createdAt: DateTime.tryParse('${m['createdAt']}') ?? DateTime(1970),
    schemaVersion: m['schemaVersion'] as int,
    activityCount: (m['activityCount'] as num?)?.toInt() ?? 0,
    files: [for (final f in (m['files'] as List? ?? const [])) '$f'],
  );
}
