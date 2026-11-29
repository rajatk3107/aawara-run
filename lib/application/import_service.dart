import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../core/utils/formatters.dart';
import '../data/import/fit_reader.dart';
import '../data/import/gpx_reader.dart';
import '../data/import/imported_activity.dart';
import '../data/import/strava_archive.dart';
import '../data/import/tcx_reader.dart';
import '../data/repositories/activity_repository.dart';
import '../data/repositories/photo_repository.dart';
import '../data/repositories/segment_repository.dart';
import '../domain/engines/splits_engine.dart';
import '../domain/engines/track_builder.dart';
import '../domain/models/activity.dart';
import '../domain/models/activity_details.dart';
import '../domain/models/distances.dart';
import '../domain/models/sport.dart';
import '../domain/engines/activity_merger.dart';

/// What an archive holds, before importing it.
class ImportPreview {
  const ImportPreview({
    required this.total,
    required this.duplicates,
    this.mergeable = 0,
    required this.withoutGps,
    required this.bySport,
    this.first,
    this.last,
  });

  final int total;

  /// Already here (same id, or the same activity recorded in this app).
  final int duplicates;

  /// Duplicates of a different activity already here (not the same one
  /// imported before): their notes and photos can be added to it.
  final int mergeable;

  /// Rows with no route file; they come in as manual activities.
  final int withoutGps;
  final Map<SportType, int> bySport;
  final DateTime? first;
  final DateTime? last;
}

class ImportResult {
  const ImportResult({
    this.imported = 0,
    this.skipped = 0,
    this.failed = 0,
    this.merged = 0,
    this.cancelled = false,
  });

  final int imported;

  /// Duplicates whose notes and photos were added to the activity here.
  final int merged;

  /// Already here, so left alone.
  final int skipped;

  /// Files that couldn't be read.
  final int failed;
  final bool cancelled;
}

/// Reads one route file (GPX, FIT or TCX, optionally gzipped). Top level so
/// it can run in a background isolate.
ImportedActivity parseRouteFile(Uint8List bytes, String name) {
  var data = bytes;
  var lower = name.toLowerCase();
  if (lower.endsWith('.gz')) {
    try {
      data = Uint8List.fromList(GZipDecoder().decodeBytes(bytes));
    } catch (_) {
      throw const ImportFormatException('That file is damaged');
    }
    lower = lower.substring(0, lower.length - 3);
  }
  String text() => utf8.decode(data, allowMalformed: true).trim();
  if (lower.endsWith('.fit')) return readFit(data);
  if (lower.endsWith('.gpx')) return readGpx(text());
  if (lower.endsWith('.tcx')) return readTcx(text());
  if (data.length > 12 && String.fromCharCodes(data.sublist(8, 12)) == '.FIT') {
    return readFit(data);
  }
  final t = text();
  if (t.contains('<gpx')) return readGpx(t);
  if (t.contains('<TrainingCenterDatabase')) return readTcx(t);
  throw const ImportFormatException(
    'Aawara Run can import GPX, FIT and TCX files',
  );
}

bool _isRouteFile(String path) {
  final n = path.toLowerCase().replaceFirst(RegExp(r'\.gz$'), '');
  return n.endsWith('.gpx') || n.endsWith('.fit') || n.endsWith('.tcx');
}

/// Brings activities from a Strava export or single files into the app.
/// Each activity is saved in its own transaction, so a cancelled or failed
/// import keeps everything before it. Records are rebuilt by the caller.
class ImportService {
  ImportService({
    required this.activities,
    required this.photos,
    required this.tempDir,
    this.segments,
  });

  final ActivityRepository activities;

  /// Times new activities on your segments, when given.
  final SegmentRepository? segments;
  final PhotoRepository photos;
  final Future<Directory> Function() tempDir;

  static const _uuid = Uuid();

  Future<ImportPreview> previewArchive(StravaArchive archive) async {
    final ids = await activities.externalIds();
    final spans = await activities.spans();
    var duplicates = 0, withoutGps = 0, mergeable = 0;
    DateTime? first, last;
    final bySport = <SportType, int>{};
    for (final e in archive.entries) {
      bySport[e.sport] = (bySport[e.sport] ?? 0) + 1;
      if (_isDuplicate(e.externalId, e.date, e.elapsed, e.sport, ids, spans)) {
        duplicates++;
        if (!ids.contains(e.externalId)) mergeable++;
      } else {
        // As the import will: a second copy in the archive is a duplicate.
        ids.add(e.externalId);
        final d = e.date;
        if (d != null) {
          spans.add(ActivitySpan(d, e.elapsed ?? Duration.zero, e.sport));
        }
      }
      final file = e.filePath;
      if (file == null || !_isRouteFile(file)) withoutGps++;
      final d = e.date;
      if (d != null) {
        if (first == null || d.isBefore(first)) first = d;
        if (last == null || d.isAfter(last)) last = d;
      }
    }
    return ImportPreview(
      total: archive.entries.length,
      duplicates: duplicates,
      mergeable: mergeable,
      withoutGps: withoutGps,
      bySport: bySport,
      first: first,
      last: last,
    );
  }

  /// With [mergeDuplicates], an entry that duplicates a different
  /// activity already here adds its description and photos to that one
  /// (its numbers and track are left alone) instead of being skipped.
  Future<ImportResult> importArchive(
    StravaArchive archive, {
    void Function(int done, int total)? onProgress,
    bool Function()? isCancelled,
    bool mergeDuplicates = false,
  }) async {
    final ids = await activities.externalIds();
    final spans = await activities.spans();
    final entries = archive.entries;
    var imported = 0, skipped = 0, failed = 0, merged = 0;
    var cancelled = false;
    for (var i = 0; i < entries.length; i++) {
      if (isCancelled?.call() ?? false) {
        cancelled = true;
        break;
      }
      final e = entries[i];
      try {
        final match = ids.contains(e.externalId)
            ? null
            : _duplicateOf(e.date, e.elapsed, e.sport, spans);
        if (mergeDuplicates && match?.id != null) {
          await _absorb(archive, match!.id!, e);
          ids.add(e.externalId);
          merged++;
        } else if (_isDuplicate(
          e.externalId,
          e.date,
          e.elapsed,
          e.sport,
          ids,
          spans,
        )) {
          // Already here from an earlier import: add strength totals an
          // older version of the importer didn't keep.
          if (e.hasStrength && ids.contains(e.externalId)) {
            await _fillStrength(
              e,
              await activities.idForExternal(e.externalId),
            );
          }
          skipped++;
        } else {
          ImportedActivity? file;
          final path = e.filePath;
          if (path != null && _isRouteFile(path)) {
            final bytes = archive.read(path);
            if (bytes != null) {
              file = await Isolate.run(() => parseRouteFile(bytes, path));
            }
          }
          final (id, span) = await _save(
            file,
            externalId: e.externalId,
            name: e.name,
            sport: e.sport,
            date: e.date,
            description: e.description,
            distance: e.distanceMeters,
            elapsed: e.elapsed,
            moving: e.moving,
            calories: e.calories,
          );
          ids.add(e.externalId);
          spans.add(span);
          await _fillStrength(e, id);
          await _matchSegments(id);
          await _attachMedia(archive, id, e.media);
          imported++;
        }
      } catch (_) {
        failed++;
      }
      onProgress?.call(i + 1, entries.length);
    }
    return ImportResult(
      imported: imported,
      skipped: skipped,
      failed: failed,
      merged: merged,
      cancelled: cancelled,
    );
  }

  /// Imports one GPX/FIT/TCX file. Returns the new activity's id, or null
  /// when it is already here. Throws [ImportFormatException] for a file it
  /// can't read.
  Future<String?> importFile(String path) async {
    final bytes = await File(path).readAsBytes();
    final externalId =
        'file:${getCrc32(bytes).toRadixString(16)}-${bytes.length}';
    final ids = await activities.externalIds();
    if (ids.contains(externalId)) return null;
    final file = await Isolate.run(() => parseRouteFile(bytes, path));
    final start = file.points.isNotEmpty
        ? file.points.first.timestamp
        : file.startedAt;
    if (start == null) {
      throw const ImportFormatException('That file has no activity in it');
    }
    final sport = file.sport ?? SportType.run;
    final elapsed = file.points.length >= 2
        ? file.points.last.timestamp.difference(file.points.first.timestamp)
        : file.elapsed;
    if (_isDuplicate(
      externalId,
      start,
      elapsed,
      sport,
      ids,
      await activities.spans(),
    )) {
      return null;
    }
    var stem = p.basename(path);
    for (final ext in ['.gz', '.gpx', '.fit', '.tcx']) {
      if (stem.toLowerCase().endsWith(ext)) {
        stem = stem.substring(0, stem.length - ext.length);
      }
    }
    final (id, _) = await _save(
      file,
      externalId: externalId,
      name: file.name ?? stem,
      sport: sport,
      date: start,
      description: file.description,
    );
    await _matchSegments(id);
    return id;
  }

  Future<void> _matchSegments(String id) async {
    try {
      await segments?.matchActivity(id);
    } catch (_) {
      // Segment times never fail an import.
    }
  }

  /// Same id, or the same kind of sport starting within 2 minutes or
  /// overlapping at least half of the shorter activity.
  bool _isDuplicate(
    String externalId,
    DateTime? start,
    Duration? elapsed,
    SportType sport,
    Set<String> ids,
    List<ActivitySpan> spans,
  ) =>
      ids.contains(externalId) ||
      _duplicateOf(start, elapsed, sport, spans) != null;

  /// The activity here that an entry is the same effort as, if any.
  ActivitySpan? _duplicateOf(
    DateTime? start,
    Duration? elapsed,
    SportType sport,
    List<ActivitySpan> spans,
  ) {
    if (start == null) return null;
    final length = elapsed ?? Duration.zero;
    final end = start.add(length);
    for (final s in spans) {
      if (s.sport.category != sport.category) continue;
      if (s.start.difference(start).abs() <= const Duration(minutes: 2)) {
        return s;
      }
      final shorter = length < s.elapsed ? length : s.elapsed;
      if (shorter <= Duration.zero) continue;
      final sEnd = s.start.add(s.elapsed);
      final from = start.isAfter(s.start) ? start : s.start;
      final to = end.isBefore(sEnd) ? end : sEnd;
      if (to.difference(from) * 2 >= shorter) return s;
    }
    return null;
  }

  /// Adds a duplicate entry's description and photos to [id].
  Future<void> _absorb(StravaArchive archive, String id, ArchiveEntry e) async {
    final here = await activities.detailsFor(id);
    if (here != null) {
      final combined = ActivityMerger.combineDetails(here, [
        ActivityDetails(
          name: e.name,
          sport: e.sport,
          description: e.description,
        ),
      ]);
      if (combined.description != here.description) {
        await activities.updateDetails(id, combined);
      }
    }
    await _fillStrength(e, id);
    await _attachMedia(archive, id, e.media);
    await activities.addAbsorbed(e.externalId);
  }

  /// Copies [e]'s strength totals onto [id] where it has none.
  Future<void> _fillStrength(ArchiveEntry e, String? id) async {
    if (id == null || !e.hasStrength) return;
    await activities.setStrength(
      id,
      weightKg: e.weightKg,
      sets: e.sets,
      reps: e.reps,
    );
  }

  Future<(String, ActivitySpan)> _save(
    ImportedActivity? file, {
    required String externalId,
    required String name,
    required SportType sport,
    DateTime? date,
    String? description,
    double? distance,
    Duration? elapsed,
    Duration? moving,
    int? calories,
  }) async {
    final details = ActivityDetails(
      name: name,
      sport: sport,
      description: description == null || description.isEmpty
          ? file?.description
          : description,
    );
    // Keep each point's heart rate with it through the sort.
    final paired = [
      for (final (i, pt) in (file?.points ?? const []).indexed)
        (pt, i < (file?.heartRate.length ?? 0) ? file!.heartRate[i] : null),
    ]..sort((a, b) => a.$1.timestamp.compareTo(b.$1.timestamp));
    final points = [for (final x in paired) x.$1];
    final heartRates = [for (final x in paired) x.$2];
    if (points.length >= 2) {
      final id = _uuid.v4();
      final builder = TrackBuilder()..restore(points);
      final track = builder.points;
      const splitter = SplitsEngine();
      final km = splitter.compute(builder, unitMeters: 1000, unitLabel: 'km');
      final mi = splitter.compute(
        builder,
        unitMeters: Distances.mile,
        unitLabel: 'mi',
      );
      final usable = km.where((s) => s.distanceMeters > 100);
      final meters = track.last.cumulativeMeters;
      final movingTime = track.last.moving;
      final total = track.last.timestamp.difference(track.first.timestamp);
      final seconds = movingTime.inMilliseconds / 1000;
      await activities.saveCompleted(
        id: id,
        name: name,
        startedAt: track.first.timestamp,
        endedAt: track.last.timestamp,
        summary: ActivitySummary(
          distanceMeters: meters,
          elapsed: total,
          moving: movingTime,
          elevationGain: track.last.elevationGain,
          avgPaceSecondsPerKm: meters > 0 ? seconds / (meters / 1000) : 0,
          bestPaceSecondsPerKm: builder.bestPace(),
          avgSpeedKmh: seconds > 0 ? meters / seconds * 3.6 : 0,
          calories:
              calories ?? file?.calories ?? Fmt.calories(meters, movingTime),
          loopCount: 0,
          milestoneCount: 0,
          newPrCount: 0,
          pointCount: track.length,
          avgAccuracy: 0,
          maxElevation: builder.maxElevation,
          minElevation: builder.minElevation,
          maxSpeedKmh: builder.maxSpeedKmh,
          fastestSplitSecondsPerKm: usable.isEmpty
              ? 0
              : usable.map((s) => s.paceSecondsPerKm).reduce(math.min),
        ),
        track: track,
        kmSplits: km,
        mileSplits: mi,
        laps: const [],
        loops: const [],
        milestones: const [],
        details: details,
        source: 'imported',
        externalId: externalId,
        heartRates: heartRates,
      );
      return (id, ActivitySpan(track.first.timestamp, total, sport));
    }

    // No route: keep the totals as a manual activity.
    final start = file?.startedAt ?? date;
    if (start == null) {
      throw const ImportFormatException('No start time for this activity');
    }
    var duration = file?.moving ?? moving ?? file?.elapsed ?? elapsed;
    if (duration == null || duration < const Duration(seconds: 1)) {
      duration = const Duration(seconds: 1);
    }
    final id = await activities.saveManual(
      details: details,
      startedAt: start,
      duration: duration,
      distanceMeters: (file?.distanceMeters ?? distance ?? 0).clamp(0, 1000000),
      source: 'imported',
      externalId: externalId,
      calories: calories ?? file?.calories,
    );
    return (id, ActivitySpan(start, elapsed ?? duration, sport, id: id));
  }

  Future<void> _attachMedia(
    StravaArchive archive,
    String id,
    List<String> media,
  ) async {
    if (media.isEmpty) return;
    final dir = Directory(p.join((await tempDir()).path, 'import-media'));
    await dir.create(recursive: true);
    final paths = <String>[];
    try {
      for (final m in media) {
        final bytes = archive.read(m);
        if (bytes == null) continue;
        final f = File(p.join(dir.path, p.basename(m)));
        await f.writeAsBytes(bytes);
        paths.add(f.path);
      }
      if (paths.isNotEmpty) await photos.addPhotos(id, paths);
    } catch (_) {
      // A photo problem never fails the activity.
    } finally {
      for (final path in paths) {
        final f = File(path);
        if (await f.exists()) await f.delete();
      }
    }
  }
}
