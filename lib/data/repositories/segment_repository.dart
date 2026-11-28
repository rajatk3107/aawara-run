import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/engines/route_privacy.dart';
import '../../domain/engines/segment_matcher.dart';
import '../../domain/models/segment.dart';
import '../../domain/models/sport.dart';
import '../database/app_database.dart';
import 'activity_repository.dart';

/// Segments and the times on them.
class SegmentRepository {
  SegmentRepository(this._db, this._activities);

  final AppDatabase _db;
  final ActivityRepository _activities;

  static const minMeters = 100.0;

  /// Makes a segment from points [startIndex]..[endIndex] of an activity.
  /// Throws [ArgumentError] when that's under 100 m.
  Future<Segment> create({
    required String name,
    required String activityId,
    required int startIndex,
    required int endIndex,
  }) async {
    final pts = await _activities.trackPointsFor(activityId);
    if (startIndex < 0 || endIndex >= pts.length || endIndex <= startIndex) {
      throw ArgumentError('Invalid range $startIndex..$endIndex');
    }
    final stretch = pts.sublist(startIndex, endIndex + 1);
    final meters =
        stretch.last.cumulativeMeters - stretch.first.cumulativeMeters;
    if (meters < minMeters) {
      throw ArgumentError.value(meters, 'meters', 'segment under 100 m');
    }
    final seg = Segment(
      id: const Uuid().v4(),
      name: name.trim().isEmpty ? 'Segment' : name.trim(),
      meters: meters,
      points: SegmentMatcher.thin(stretch),
      createdAt: DateTime.now(),
    );
    await _db
        .into(_db.segments)
        .insert(
          SegmentsCompanion.insert(
            id: seg.id,
            name: seg.name,
            distanceMeters: seg.meters,
            pointsJson: jsonEncode([
              for (final (lat, lon) in seg.points) [lat, lon],
            ]),
            createdAt: seg.createdAt,
          ),
        );
    return seg;
  }

  Segment _segment(SegmentRow r) => Segment(
    id: r.id,
    name: r.name,
    meters: r.distanceMeters,
    points: [
      for (final p in jsonDecode(r.pointsJson) as List)
        (((p as List)[0] as num).toDouble(), (p[1] as num).toDouble()),
    ],
    createdAt: r.createdAt,
  );

  Future<List<Segment>> all() async => [
    for (final r in await (_db.select(
      _db.segments,
    )..orderBy([(s) => OrderingTerm.desc(s.createdAt)])).get())
      _segment(r),
  ];

  Future<Segment?> byId(String id) async {
    final r = await (_db.select(
      _db.segments,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    return r == null ? null : _segment(r);
  }

  Future<void> rename(String id, String name) => (_db.update(
    _db.segments,
  )..where((s) => s.id.equals(id))).write(SegmentsCompanion(name: Value(name)));

  Future<void> delete(String id) =>
      (_db.delete(_db.segments)..where((s) => s.id.equals(id))).go();

  /// Times [segment] on every run; returns how many passes were found.
  Future<int> matchAll(
    Segment segment, {
    void Function(int done, int total)? onProgress,
  }) async {
    final rows = await _activities.allActivities();
    var found = 0;
    for (var i = 0; i < rows.length; i++) {
      found += await _match(rows[i], [segment]);
      onProgress?.call(i + 1, rows.length);
    }
    return found;
  }

  /// Times one activity on every segment, replacing earlier times.
  Future<void> matchActivity(String activityId) async {
    final row = await _activities.activityById(activityId);
    if (row == null) return;
    await _match(row, await all());
  }

  Future<int> _match(ActivityRow row, List<Segment> segments) async {
    final eligible =
        !row.isManual && SportType.fromId(row.sportType).countsTowardRunRecords;
    final ids = [for (final s in segments) s.id];
    if (ids.isEmpty) return 0;
    await (_db.delete(
      _db.segmentEfforts,
    )..where((e) => e.activityId.equals(row.id) & e.segmentId.isIn(ids))).go();
    if (!eligible) return 0;
    final bounds = _bounds(row.boundsJson);
    final candidates = [
      for (final s in segments)
        if (bounds == null || _overlaps(bounds, s.points)) s,
    ];
    if (candidates.isEmpty) return 0;
    final track = await _activities.trackPointsFor(row.id);
    var found = 0;
    for (final s in candidates) {
      for (final pass in SegmentMatcher.match(s.points, s.meters, track)) {
        await _db
            .into(_db.segmentEfforts)
            .insert(
              SegmentEffortsCompanion.insert(
                segmentId: s.id,
                activityId: row.id,
                startTime: pass.start,
                elapsedMs: pass.elapsed.inMilliseconds,
                startMeters: track[pass.startIndex].cumulativeMeters,
                endMeters: track[pass.endIndex].cumulativeMeters,
              ),
            );
        found++;
      }
    }
    return found;
  }

  /// Every time on [segmentId], fastest first.
  Future<List<SegmentEffort>> efforts(String segmentId) async {
    final seg = await byId(segmentId);
    if (seg == null) return const [];
    final q =
        _db.select(_db.segmentEfforts).join([
            innerJoin(
              _db.activities,
              _db.activities.id.equalsExp(_db.segmentEfforts.activityId),
            ),
          ])
          ..where(_db.segmentEfforts.segmentId.equals(segmentId))
          ..orderBy([OrderingTerm.asc(_db.segmentEfforts.elapsedMs)]);
    final rows = await q.get();
    return [
      for (final (i, r) in rows.indexed)
        SegmentEffort(
          segment: seg,
          activityId: r.readTable(_db.activities).id,
          activityName: r.readTable(_db.activities).name,
          start: r.readTable(_db.segmentEfforts).startTime,
          elapsed: Duration(
            milliseconds: r.readTable(_db.segmentEfforts).elapsedMs,
          ),
          rank: i + 1,
          total: rows.length,
        ),
    ];
  }

  /// This activity's times, each ranked on its segment.
  Future<List<SegmentEffort>> effortsFor(String activityId) async {
    final segIds = {
      for (final r in await (_db.select(
        _db.segmentEfforts,
      )..where((e) => e.activityId.equals(activityId))).get())
        r.segmentId,
    };
    final out = <SegmentEffort>[];
    for (final id in segIds) {
      final board = await efforts(id);
      out.addAll(board.where((e) => e.activityId == activityId));
    }
    out.sort((a, b) => a.start.compareTo(b.start));
    return out;
  }

  /// Each segment with its best time and how many times it's been run.
  Future<List<(Segment, Duration?, int)>> summaries() async {
    final out = <(Segment, Duration?, int)>[];
    for (final s in await all()) {
      final board = await efforts(s.id);
      out.add((s, board.isEmpty ? null : board.first.elapsed, board.length));
    }
    return out;
  }

  static (double, double, double, double)? _bounds(String? json) {
    if (json == null) return null;
    try {
      final m = jsonDecode(json) as Map;
      return (
        (m['minLat'] as num).toDouble(),
        (m['maxLat'] as num).toDouble(),
        (m['minLon'] as num).toDouble(),
        (m['maxLon'] as num).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Whether the activity's box (grown by ~50 m) holds the segment's ends.
  static bool _overlaps(
    (double, double, double, double) b,
    List<RoutePoint> seg,
  ) {
    const pad = 0.0005;
    bool inside(RoutePoint p) =>
        p.$1 >= b.$1 - pad &&
        p.$1 <= b.$2 + pad &&
        p.$2 >= b.$3 - pad &&
        p.$2 <= b.$4 + pad;
    return seg.isNotEmpty && inside(seg.first) && inside(seg.last);
  }
}
