import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../domain/models/sport.dart';
import 'csv.dart';
import 'imported_activity.dart';
import 'sport_names.dart';

/// One row of a Strava export's `activities.csv`.
class ArchiveEntry {
  const ArchiveEntry({
    required this.externalId,
    required this.name,
    required this.sport,
    this.date,
    this.description,
    this.filePath,
    this.distanceMeters,
    this.elapsed,
    this.moving,
    this.calories,
    this.weightKg,
    this.sets,
    this.reps,
    this.media = const [],
  });

  /// `strava:<Activity ID>`.
  final String externalId;
  final String name;
  final SportType sport;

  /// Start time, UTC.
  final DateTime? date;
  final String? description;

  /// Route file inside the archive, e.g. `activities/123.fit.gz`.
  final String? filePath;
  final double? distanceMeters;
  final Duration? elapsed;
  final Duration? moving;
  final int? calories;

  /// Strength totals ("Total Weight Lifted" in kg, "Total Sets", "Total
  /// Reps"), which apps such as Hevy report for weight training.
  final double? weightKg;
  final int? sets;
  final int? reps;

  bool get hasStrength => weightKg != null || sets != null || reps != null;

  /// Photos inside the archive, e.g. `media/abc.jpg`.
  final List<String> media;
}

/// A Strava "Download your archive" export: the zip as delivered, or the
/// folder it unzips to.
class StravaArchive {
  StravaArchive._(this.entries, this._read, this._close);

  final List<ArchiveEntry> entries;
  final Uint8List? Function(String path) _read;
  final void Function() _close;

  /// Opens a zip or an unzipped folder. Throws [ImportFormatException] when
  /// it isn't a Strava export.
  static StravaArchive open(String path) =>
      FileSystemEntity.isDirectorySync(path) ? _folder(path) : _zip(path);

  /// The bytes of a file inside the export, or null when it's missing.
  Uint8List? read(String path) => _read(path);

  void close() => _close();

  static const _notAnExport = ImportFormatException(
    "That isn't a Strava export (no activities.csv inside)",
  );

  static StravaArchive _folder(String dir) {
    final csv = File(p.join(dir, 'activities.csv'));
    if (!csv.existsSync()) throw _notAnExport;
    return StravaArchive._(_entries(csv.readAsStringSync()), (path) {
      final f = File(p.join(dir, p.joinAll(p.posix.split(path))));
      return f.existsSync() ? f.readAsBytesSync() : null;
    }, () {});
  }

  static StravaArchive _zip(String path) {
    final input = InputFileStream(path);
    final Archive archive;
    try {
      archive = ZipDecoder().decodeStream(input);
    } catch (_) {
      input.closeSync();
      throw const ImportFormatException("That file isn't a zip archive");
    }
    final csvEntries = [
      for (final f in archive)
        if (f.isFile &&
            (f.name == 'activities.csv' || f.name.endsWith('/activities.csv')))
          f,
    ]..sort((a, b) => a.name.length.compareTo(b.name.length));
    if (csvEntries.isEmpty) {
      input.closeSync();
      throw _notAnExport;
    }
    final prefix = csvEntries.first.name.substring(
      0,
      csvEntries.first.name.length - 'activities.csv'.length,
    );
    final text = utf8.decode(
      csvEntries.first.readBytes() ?? const [],
      allowMalformed: true,
    );
    return StravaArchive._(
      _entries(text),
      (name) => archive.findFile('$prefix$name')?.readBytes(),
      input.closeSync,
    );
  }

  static final _dateFormat = DateFormat('MMM d, y, h:mm:ss a', 'en_US');

  static List<ArchiveEntry> _entries(String text) {
    final rows = parseCsv(text);
    if (rows.isEmpty) throw _notAnExport;
    final header = rows.first;
    final columns = <String, List<int>>{};
    for (var i = 0; i < header.length; i++) {
      columns.putIfAbsent(header[i].trim(), () => []).add(i);
    }
    if (!columns.containsKey('Activity ID')) throw _notAnExport;

    // Some names repeat; the later column holds plain numbers (metres,
    // seconds), so it wins when it has a value.
    String? cell(List<String> row, String name) {
      for (final i in (columns[name] ?? const <int>[]).reversed) {
        if (i < row.length && row[i].trim().isNotEmpty) return row[i].trim();
      }
      return null;
    }

    double? number(List<String> row, String name) =>
        double.tryParse(cell(row, name) ?? '');
    double? positive(double? v) => v != null && v > 0 ? v : null;
    Duration? seconds(List<String> row, String name) {
      final s = number(row, name);
      return s == null ? null : Duration(milliseconds: (s * 1000).round());
    }

    return [
      for (final row in rows.skip(1))
        if (cell(row, 'Activity ID') != null)
          ArchiveEntry(
            externalId: 'strava:${cell(row, 'Activity ID')}',
            name: cell(row, 'Activity Name') ?? 'Activity',
            sport:
                sportFromName(cell(row, 'Activity Type')) ?? SportType.workout,
            date: _date(cell(row, 'Activity Date')),
            description: cell(row, 'Activity Description'),
            filePath: cell(row, 'Filename'),
            distanceMeters: number(row, 'Distance'),
            elapsed: seconds(row, 'Elapsed Time'),
            moving: seconds(row, 'Moving Time'),
            calories: number(row, 'Calories')?.round(),
            weightKg: positive(number(row, 'Total Weight Lifted')),
            sets: positive(number(row, 'Total Sets'))?.round(),
            reps: positive(number(row, 'Total Reps'))?.round(),
            media: [
              for (final m in (cell(row, 'Media') ?? '').split('|'))
                if (m.trim().isNotEmpty) m.trim(),
            ],
          ),
    ];
  }

  /// Strava writes "Nov 12, 2026, 1:45:03 AM" in UTC.
  static DateTime? _date(String? raw) {
    if (raw == null) return null;
    try {
      return _dateFormat.parseUtc(raw.replaceAll(RegExp(r'[  ]'), ' '));
    } on FormatException {
      return null;
    }
  }
}
