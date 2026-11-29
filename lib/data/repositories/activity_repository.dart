import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/formatters.dart';

import '../../domain/engines/activity_merger.dart';
import '../../domain/engines/route_matcher.dart';
import '../../domain/engines/splits_engine.dart';
import '../../domain/engines/track_builder.dart';
import '../../domain/engines/track_sampler.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/activity_details.dart';
import '../../domain/models/activity_naming.dart';
import '../../domain/models/activity_track.dart';
import '../../domain/models/distances.dart';
import '../../domain/models/effort_entry.dart';
import '../../domain/models/gps_point.dart';
import '../../domain/models/matched_activity.dart';
import '../../domain/engines/heart_rate.dart';
import '../../domain/models/effort_sample.dart';
import '../../domain/models/sport.dart';
import '../database/app_database.dart';

/// Persistence for activities and all derived analytics.
///
/// Raw GPS points are written once and never mutated, so every statistic can
/// be recomputed from the original data.
class ActivityRepository {
  ActivityRepository(this._db);

  final AppDatabase _db;

  /// Persists a completed activity and all its analytics in one transaction.
  Future<void> saveCompleted({
    required String id,
    required String name,
    required DateTime startedAt,
    required DateTime endedAt,
    required ActivitySummary summary,
    required List<TrackPoint> track,
    required List<RunSplit> kmSplits,
    required List<RunSplit> mileSplits,
    required List<Lap> laps,
    required List<Loop> loops,
    required List<Milestone> milestones,
    List<BestEffort> bestEfforts = const [],
    String status = 'completed',
    ActivityDetails? details,
    String source = 'recorded',
    String? externalId,
    List<int?> heartRates = const [],
  }) async {
    details?.validate();
    final heart = HeartStats.of(heartRates);
    await _db.transaction(() async {
      await _db
          .into(_db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: id,
              name: Value(name),
              startedAt: startedAt,
              endedAt: Value(endedAt),
              distanceMeters: Value(summary.distanceMeters),
              elapsedMs: Value(summary.elapsed.inMilliseconds),
              movingMs: Value(summary.moving.inMilliseconds),
              elevationGain: Value(summary.elevationGain),
              avgPaceSecondsPerKm: Value(summary.avgPaceSecondsPerKm),
              bestPaceSecondsPerKm: Value(summary.bestPaceSecondsPerKm),
              avgSpeedKmh: Value(summary.avgSpeedKmh),
              calories: Value(summary.calories),
              loopCount: Value(summary.loopCount),
              milestoneCount: Value(summary.milestoneCount),
              newPrCount: Value(summary.newPrCount),
              pointCount: Value(summary.pointCount),
              avgAccuracy: Value(summary.avgAccuracy),
              maxElevation: Value(summary.maxElevation),
              minElevation: Value(summary.minElevation),
              maxSpeedKmh: Value(summary.maxSpeedKmh),
              fastestSplitSecondsPerKm: Value(summary.fastestSplitSecondsPerKm),
              status: Value(status),
              boundsJson: Value(_boundsJson(track)),
              sportType: Value(details?.sport.id ?? 'run'),
              description: Value(details?.description),
              privateNotes: Value(details?.privateNotes),
              tag: Value(details?.tag?.id),
              perceivedEffort: Value(details?.perceivedEffort),
              gearId: Value(details?.gearId),
              hideStartMeters: Value(details?.hideStartMeters ?? 0),
              hideEndMeters: Value(details?.hideEndMeters ?? 0),
              source: Value(source),
              externalId: Value(externalId),
              avgHeartRate: Value(heart?.$1),
              maxHeartRate: Value(heart?.$2),
            ),
            mode: InsertMode.insertOrReplace,
          );

      await _insertPoints(id, track, heartRates: heartRates);
      await _insertSplits(id, [...kmSplits, ...mileSplits]);
      await _insertLaps(id, laps);
      await _insertLoops(id, loops);
      await _insertMilestones(id, milestones);
      await _insertBestEfforts(id, bestEfforts);
    });
  }

  String? _boundsJson(List<TrackPoint> track) {
    if (track.isEmpty) return null;
    var minLat = track.first.lat, maxLat = track.first.lat;
    var minLon = track.first.lon, maxLon = track.first.lon;
    for (final p in track) {
      if (p.lat < minLat) minLat = p.lat;
      if (p.lat > maxLat) maxLat = p.lat;
      if (p.lon < minLon) minLon = p.lon;
      if (p.lon > maxLon) maxLon = p.lon;
    }
    return jsonEncode({
      'minLat': minLat,
      'maxLat': maxLat,
      'minLon': minLon,
      'maxLon': maxLon,
    });
  }

  Future<void> _insertPoints(
    String activityId,
    List<TrackPoint> track, {
    List<int?> heartRates = const [],
  }) async {
    const batchSize = 500;
    for (var start = 0; start < track.length; start += batchSize) {
      final end = (start + batchSize).clamp(0, track.length);
      await _db.batch((batch) {
        for (var i = start; i < end; i++) {
          final tp = track[i];
          batch.insert(
            _db.gpsPoints,
            GpsPointsCompanion.insert(
              activityId: activityId,
              sequence: i,
              lat: tp.lat,
              lon: tp.lon,
              timestamp: tp.timestamp,
              altitude: Value(tp.point.altitude),
              accuracy: Value(tp.accuracy),
              speed: Value(tp.point.speed),
              bearing: Value(tp.point.bearing),
              cumulativeMeters: Value(tp.cumulativeMeters),
              movingMs: Value(tp.moving.inMilliseconds),
              heartRate: Value(i < heartRates.length ? heartRates[i] : null),
            ),
          );
        }
      });
    }
  }

  /// The highest heart rate in any activity, or null.
  Future<int?> highestHeartRate() async {
    final max = _db.activities.maxHeartRate.max();
    final row = await (_db.selectOnly(
      _db.activities,
    )..addColumns([max])).getSingle();
    return row.read(max);
  }

  /// Replaces the heart rate on an activity's points (in point order) and
  /// its average and max.
  Future<void> setHeartRates(String activityId, List<int?> hr) async {
    final stats = HeartStats.of(hr);
    await _db.transaction(() async {
      await _db.batch((batch) {
        for (var i = 0; i < hr.length; i++) {
          batch.update(
            _db.gpsPoints,
            GpsPointsCompanion(heartRate: Value(hr[i])),
            where: (t) =>
                t.activityId.equals(activityId) & t.sequence.equals(i),
          );
        }
      });
      await (_db.update(
        _db.activities,
      )..where((a) => a.id.equals(activityId))).write(
        ActivitiesCompanion(
          avgHeartRate: Value(stats?.$1),
          maxHeartRate: Value(stats?.$2),
        ),
      );
    });
  }

  /// Heart rate per stored point, in point order (null where none).
  Future<List<int?>> heartRatesFor(String activityId) async {
    final rows =
        await (_db.selectOnly(_db.gpsPoints)
              ..addColumns([_db.gpsPoints.heartRate])
              ..where(_db.gpsPoints.activityId.equals(activityId))
              ..orderBy([OrderingTerm.asc(_db.gpsPoints.sequence)]))
            .get();
    return [for (final r in rows) r.read(_db.gpsPoints.heartRate)];
  }

  Future<void> _insertSplits(String activityId, List<RunSplit> splits) async {
    if (splits.isEmpty) return;
    await _db.batch((batch) {
      for (final s in splits) {
        batch.insert(
          _db.splits,
          SplitsCompanion.insert(
            activityId: activityId,
            index: s.index,
            unit: s.unit,
            startMeters: s.startMeters,
            endMeters: s.endMeters,
            startTime: s.startTime,
            endTime: s.endTime,
            durationMs: s.duration.inMilliseconds,
            elevationGain: Value(s.elevationGain),
            quality: Value(s.quality.name),
            isPartial: Value(s.isPartial),
          ),
        );
      }
    });
  }

  Future<void> _insertLaps(String activityId, List<Lap> laps) async {
    if (laps.isEmpty) return;
    await _db.batch((batch) async {
      for (final l in laps) {
        batch.insert(
          _db.laps,
          LapsCompanion.insert(
            activityId: activityId,
            index: l.index,
            startTime: l.startTime,
            endTime: l.endTime,
            startMeters: l.startMeters,
            endMeters: l.endMeters,
            startLat: l.startLat,
            startLon: l.startLon,
            endLat: l.endLat,
            endLon: l.endLon,
            durationMs: l.duration.inMilliseconds,
            elevationGain: Value(l.elevationGain),
            label: Value(l.label),
            kind: Value(l.kind),
            targetFast: Value(l.targetFast),
            targetSlow: Value(l.targetSlow),
          ),
        );
      }
    });
  }

  Future<void> _insertLoops(String activityId, List<Loop> loops) async {
    if (loops.isEmpty) return;
    await _db.batch((batch) async {
      for (final l in loops) {
        batch.insert(
          _db.loops,
          LoopsCompanion.insert(
            activityId: activityId,
            index: l.index,
            startTime: l.startTime,
            endTime: l.endTime,
            startMeters: l.startMeters,
            endMeters: l.endMeters,
            startLat: l.startLat,
            startLon: l.startLon,
            durationMs: l.duration.inMilliseconds,
            elevationGain: Value(l.elevationGain),
            autoDetected: Value(l.autoDetected),
          ),
        );
      }
    });
  }

  Future<void> _insertMilestones(
    String activityId,
    List<Milestone> milestones,
  ) async {
    if (milestones.isEmpty) return;
    await _db.batch((batch) async {
      for (final m in milestones) {
        batch.insert(
          _db.milestones,
          MilestonesCompanion.insert(
            activityId: activityId,
            meters: m.meters,
            label: m.label,
            crossedAt: m.crossedAt,
            movingMs: m.moving.inMilliseconds,
            paceSecondsPerKm: m.paceSecondsPerKm,
            speedKmh: m.speedKmh,
            previousBestSeconds: Value(m.previousBestSeconds),
            isPersonalRecord: Value(m.isPersonalRecord),
          ),
        );
      }
    });
  }

  /// Keeps only stored points [startIndex]..[endIndex] (inclusive) and
  /// recomputes everything derived from them: distance, times, pace,
  /// elevation, splits and bounds. Laps and loops outside the kept window
  /// are removed and the rest shifted to the new start; milestones are
  /// recording-time crossings and are dropped. Best efforts must be rebuilt
  /// afterwards with `RecordsService.rebuildAll()`.
  ///
  /// Throws [ArgumentError] (changing nothing) for invalid indices, fewer
  /// than two kept points, or less than 50 m kept.
  Future<void> cropActivity(
    String id, {
    required int startIndex,
    required int endIndex,
  }) async {
    final all = await trackPointsFor(id);
    if (startIndex < 0 || endIndex >= all.length || endIndex <= startIndex) {
      throw ArgumentError(
        'Invalid crop range $startIndex..$endIndex '
        'for ${all.length} points',
      );
    }
    final kept = all.sublist(startIndex, endIndex + 1);
    final allHr = await heartRatesFor(id);
    final keptHr = [
      for (var i = startIndex; i <= endIndex; i++)
        i < allHr.length ? allHr[i] : null,
    ];
    final hrStats = HeartStats.of(keptHr);
    final first = kept.first;
    final rebased = [
      for (final p in kept)
        TrackPoint(
          point: p.point,
          cumulativeMeters: p.cumulativeMeters - first.cumulativeMeters,
          elapsed: p.timestamp.difference(first.timestamp),
          moving: p.moving - first.moving,
        ),
    ];
    final distance = rebased.last.cumulativeMeters;
    if (distance < 50) {
      throw ArgumentError.value(distance, 'distance', 'crop keeps under 50 m');
    }

    final track = TrackBuilder()..restoreAnnotated(rebased);
    // Elevation is recomputed from altitudes; it isn't stored per point.
    final elevation = TrackBuilder()..restore([for (final p in kept) p.point]);
    const splitter = SplitsEngine();
    final kmSplits = splitter.compute(track, unitMeters: 1000, unitLabel: 'km');
    final mileSplits = splitter.compute(
      track,
      unitMeters: Distances.mile,
      unitLabel: 'mi',
    );
    final usable = kmSplits.where((s) => s.distanceMeters > 100);
    final fastest = usable.isEmpty
        ? 0.0
        : usable.map((s) => s.paceSecondsPerKm).reduce((a, b) => a < b ? a : b);

    final moving = rebased.last.moving;
    final elapsed = rebased.last.timestamp.difference(first.timestamp);
    final km = distance / 1000;
    final startAt = first.timestamp;
    final endAt = rebased.last.timestamp;
    final offset = first.cumulativeMeters;

    await _db.transaction(() async {
      await (_db.delete(
        _db.gpsPoints,
      )..where((t) => t.activityId.equals(id))).go();
      await _insertPoints(id, rebased, heartRates: keptHr);
      await (_db.delete(
        _db.splits,
      )..where((t) => t.activityId.equals(id))).go();
      await _insertSplits(id, [...kmSplits, ...mileSplits]);
      await (_db.delete(
        _db.milestones,
      )..where((t) => t.activityId.equals(id))).go();

      await (_db.delete(_db.laps)..where(
            (t) =>
                t.activityId.equals(id) &
                (t.startTime.isSmallerThanValue(startAt) |
                    t.endTime.isBiggerThanValue(endAt)),
          ))
          .go();
      await _db.customStatement(
        'UPDATE laps SET start_meters = start_meters - ?, '
        'end_meters = end_meters - ? WHERE activity_id = ?',
        [offset, offset, id],
      );
      await (_db.delete(_db.loops)..where(
            (t) =>
                t.activityId.equals(id) &
                (t.startTime.isSmallerThanValue(startAt) |
                    t.endTime.isBiggerThanValue(endAt)),
          ))
          .go();
      await _db.customStatement(
        'UPDATE loops SET start_meters = start_meters - ?, '
        'end_meters = end_meters - ? WHERE activity_id = ?',
        [offset, offset, id],
      );
      final loopCount = await (_db.select(
        _db.loops,
      )..where((t) => t.activityId.equals(id))).get().then((r) => r.length);

      await (_db.update(_db.activities)..where((t) => t.id.equals(id))).write(
        ActivitiesCompanion(
          startedAt: Value(startAt),
          endedAt: Value(endAt),
          avgHeartRate: Value(hrStats?.$1),
          maxHeartRate: Value(hrStats?.$2),
          distanceMeters: Value(distance),
          elapsedMs: Value(elapsed.inMilliseconds),
          movingMs: Value(moving.inMilliseconds),
          avgPaceSecondsPerKm: Value(
            km > 0 ? moving.inMilliseconds / 1000 / km : 0,
          ),
          bestPaceSecondsPerKm: Value(track.bestPace()),
          avgSpeedKmh: Value(
            moving.inMilliseconds > 0
                ? km / (moving.inMilliseconds / 3600000)
                : 0,
          ),
          calories: Value(Fmt.calories(distance, moving)),
          elevationGain: Value(
            elevation.points.isEmpty ? 0 : elevation.points.last.elevationGain,
          ),
          maxElevation: Value(elevation.maxElevation),
          minElevation: Value(elevation.minElevation),
          maxSpeedKmh: Value(elevation.maxSpeedKmh),
          fastestSplitSecondsPerKm: Value(fastest),
          pointCount: Value(rebased.length),
          milestoneCount: const Value(0),
          loopCount: Value(loopCount),
          boundsJson: Value(_boundsJson(rebased)),
        ),
      );
    });
  }

  /// Every run (including this one) that follows the same route as [id],
  /// oldest first. Empty for manual entries and non-running sports.
  Future<List<MatchedActivity>> matchedActivities(String id) async {
    final me = await activityById(id);
    if (me == null || me.isManual) return const [];
    if (!SportType.fromId(me.sportType).countsTowardRunRecords) return const [];
    final mine = await pointsFor(id);
    if (mine.length < 2) return const [];

    MatchedActivity toMatch(ActivityRow a) => MatchedActivity(
      activityId: a.id,
      name: a.name,
      startedAt: a.startedAt,
      distanceMeters: a.distanceMeters,
      moving: Duration(milliseconds: a.movingMs),
      paceSecondsPerKm: a.avgPaceSecondsPerKm,
    );

    final out = <MatchedActivity>[toMatch(me)];
    for (final a in await allActivities()) {
      if (a.id == id || a.isManual) continue;
      if (!SportType.fromId(a.sportType).countsTowardRunRecords) continue;
      // Cheap filter before comparing tracks.
      final longer = a.distanceMeters > me.distanceMeters
          ? a.distanceMeters
          : me.distanceMeters;
      if (longer <= 0 ||
          (a.distanceMeters - me.distanceMeters).abs() > 0.15 * longer) {
        continue;
      }
      // Two one-row queries rule out most candidates before loading a
      // whole track.
      final ends = await endpointsFor(a.id);
      if (ends == null ||
          !endpointsMatch(mine.first, mine.last, ends.$1, ends.$2)) {
        continue;
      }
      if (isSameRoute(mine, await pointsFor(a.id))) out.add(toMatch(a));
    }
    return out..sort((x, y) => x.startedAt.compareTo(y.startedAt));
  }

  /// Every stored effort at [meters], fastest first.
  Future<List<EffortEntry>> effortsAtDistance(double meters) async {
    final q =
        _db.select(_db.bestEfforts).join([
            innerJoin(
              _db.activities,
              _db.activities.id.equalsExp(_db.bestEfforts.activityId),
            ),
          ])
          ..where(
            _db.bestEfforts.distanceMeters.isBetweenValues(
              meters - 0.5,
              meters + 0.5,
            ),
          )
          ..orderBy([OrderingTerm.asc(_db.bestEfforts.seconds)]);
    final rows = await q.get();
    return [
      for (final r in rows)
        EffortEntry(
          activityId: r.readTable(_db.activities).id,
          activityName: r.readTable(_db.activities).name,
          startedAt: r.readTable(_db.activities).startedAt,
          seconds: r.readTable(_db.bestEfforts).seconds,
        ),
    ];
  }

  /// Replaces an activity's stored best efforts (used by the records
  /// rebuild and by crop).
  Future<void> replaceBestEfforts(String activityId, List<BestEffort> efforts) {
    return _db.transaction(() async {
      await (_db.delete(
        _db.bestEfforts,
      )..where((t) => t.activityId.equals(activityId))).go();
      await _insertBestEfforts(activityId, efforts);
    });
  }

  /// Removes every stored best effort, before a full records rebuild.
  Future<void> clearAllBestEfforts() => _db.delete(_db.bestEfforts).go();

  Future<void> setNewPrCount(String activityId, int count) =>
      (_db.update(_db.activities)..where((t) => t.id.equals(activityId))).write(
        ActivitiesCompanion(newPrCount: Value(count)),
      );

  Future<void> _insertBestEfforts(
    String activityId,
    List<BestEffort> efforts,
  ) async {
    if (efforts.isEmpty) return;
    await _db.batch((batch) {
      for (final e in efforts) {
        batch.insert(
          _db.bestEfforts,
          BestEffortsCompanion.insert(
            activityId: activityId,
            distanceMeters: e.distanceMeters,
            label: e.label,
            seconds: e.seconds,
            rank: Value(e.rank),
            previousBestSeconds: Value(e.previousBestSeconds),
          ),
        );
      }
    });
  }

  /// All-time rank for each effort, keyed by distance.
  ///
  /// Rank 1 means nothing recorded at that distance was faster. Ranks beyond
  /// [limit] come back as null so the UI only shows meaningful placements.
  Future<Map<double, int?>> ranksForEfforts(
    Map<double, int> efforts, {
    int limit = 3,
  }) async {
    if (efforts.isEmpty) return const {};
    final rows = await _db.select(_db.bestEfforts).get();
    return {
      for (final entry in efforts.entries)
        entry.key: () {
          final faster = rows
              .where(
                (r) =>
                    (r.distanceMeters - entry.key).abs() < 0.5 &&
                    r.seconds < entry.value,
              )
              .length;
          final rank = faster + 1;
          return rank <= limit ? rank : null;
        }(),
    };
  }

  /// Best efforts recorded for an activity, best rank first.
  Future<List<BestEffort>> bestEffortsFor(String activityId) async {
    final rows =
        await (_db.select(_db.bestEfforts)
              ..where((t) => t.activityId.equals(activityId))
              ..orderBy([
                (t) => OrderingTerm(expression: t.rank, nulls: NullsOrder.last),
                (t) => OrderingTerm.asc(t.distanceMeters),
              ]))
            .get();
    return rows
        .map(
          (r) => BestEffort(
            distanceMeters: r.distanceMeters,
            label: r.label,
            seconds: r.seconds,
            rank: r.rank,
            previousBestSeconds: r.previousBestSeconds,
          ),
        )
        .toList();
  }

  /// Where each activity of [year] with a GPS track started.
  Future<List<(String, double, double, DateTime)>> startPoints(int year) async {
    final rows = await _db
        .customSelect(
          'SELECT a.id, a.started_at, g.lat, g.lon FROM activities a '
          'JOIN gps_points g ON g.activity_id = a.id AND g.sequence = 0 '
          'WHERE a.started_at >= ? AND a.started_at < ?',
          variables: [
            Variable.withDateTime(DateTime(year)),
            Variable.withDateTime(DateTime(year + 1)),
          ],
          readsFrom: {_db.gpsPoints, _db.activities},
        )
        .get();
    return [
      for (final r in rows)
        (
          r.read<String>('id'),
          r.read<double>('lat'),
          r.read<double>('lon'),
          r.read<DateTime>('started_at'),
        ),
    ];
  }

  /// Where the most recent activity with a GPS track started, or null.
  Future<(double, double)?> lastStartPoint() async {
    final row = await _db
        .customSelect(
          'SELECT lat, lon FROM gps_points WHERE activity_id = ('
          ' SELECT a.id FROM activities a WHERE EXISTS ('
          '  SELECT 1 FROM gps_points g WHERE g.activity_id = a.id)'
          ' ORDER BY a.started_at DESC LIMIT 1) '
          'ORDER BY sequence LIMIT 1',
          readsFrom: {_db.gpsPoints, _db.activities},
        )
        .getSingleOrNull();
    return row == null
        ? null
        : (row.read<double>('lat'), row.read<double>('lon'));
  }

  /// All activities, newest first.
  Future<List<ActivityRow>> allActivities() {
    return (_db.select(
      _db.activities,
    )..orderBy([(t) => OrderingTerm.desc(t.startedAt)])).get();
  }

  Stream<List<ActivityRow>> watchActivities() {
    return (_db.select(
      _db.activities,
    )..orderBy([(t) => OrderingTerm.desc(t.startedAt)])).watch();
  }

  Future<ActivityRow?> activityById(String id) {
    return (_db.select(
      _db.activities,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Logs an activity entered by hand (treadmill, gym, yoga …). There is no
  /// GPS track, so no splits, routes or best efforts. Throws [ArgumentError]
  /// for a zero duration, a distance outside 0–1000 km, or a start time
  /// more than five minutes in the future; nothing is written in that case.
  Future<String> saveManual({
    required ActivityDetails details,
    required DateTime startedAt,
    required Duration duration,
    double distanceMeters = 0,
    double? weightKg,
    String source = 'recorded',
    String? externalId,
    int? calories,
  }) async {
    if (duration < const Duration(seconds: 1)) {
      throw ArgumentError.value(duration, 'duration', 'must be at least 1 s');
    }
    if (distanceMeters < 0 || distanceMeters > 1000000) {
      throw ArgumentError.value(
        distanceMeters,
        'distanceMeters',
        'must be 0–1000 km',
      );
    }
    if (startedAt.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
      throw ArgumentError.value(startedAt, 'startedAt', 'is in the future');
    }
    details.validate();

    final typed = details.name.trim();
    final name = typed.isEmpty
        ? defaultActivityName(details.sport, startedAt)
        : typed;
    final km = distanceMeters / 1000.0;
    final seconds = duration.inMilliseconds / 1000.0;
    final id = const Uuid().v4();

    await _db
        .into(_db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: id,
            name: Value(name),
            startedAt: startedAt,
            endedAt: Value(startedAt.add(duration)),
            distanceMeters: Value(distanceMeters),
            elapsedMs: Value(duration.inMilliseconds),
            movingMs: Value(duration.inMilliseconds),
            avgPaceSecondsPerKm: Value(km > 0 ? seconds / km : 0),
            avgSpeedKmh: Value(km > 0 ? km / (seconds / 3600.0) : 0),
            calories: Value(
              calories ??
                  Fmt.calories(
                    distanceMeters,
                    duration,
                    weightKg: weightKg ?? 70,
                  ),
            ),
            isManual: const Value(true),
            source: Value(source),
            externalId: Value(externalId),
            sportType: Value(details.sport.id),
            description: Value(details.description),
            privateNotes: Value(details.privateNotes),
            tag: Value(details.tag?.id),
            perceivedEffort: Value(details.perceivedEffort),
            gearId: Value(details.gearId),
          ),
        );
    return id;
  }

  /// The user-editable details of an activity, or null if it doesn't exist.
  Future<ActivityDetails?> detailsFor(String id) async {
    final row = await activityById(id);
    if (row == null) return null;
    return ActivityDetails(
      name: row.name,
      sport: SportType.fromId(row.sportType),
      description: row.description,
      privateNotes: row.privateNotes,
      tag: ActivityTag.fromId(row.tag),
      perceivedEffort: row.perceivedEffort,
      gearId: row.gearId,
      hideStartMeters: row.hideStartMeters,
      hideEndMeters: row.hideEndMeters,
    );
  }

  /// Writes the editable details. Throws [ArgumentError] (and writes
  /// nothing) when a value is out of range.
  Future<void> updateDetails(String id, ActivityDetails d) async {
    d.validate();
    await (_db.update(_db.activities)..where((t) => t.id.equals(id))).write(
      ActivitiesCompanion(
        name: Value(d.name),
        sportType: Value(d.sport.id),
        description: Value(d.description),
        privateNotes: Value(d.privateNotes),
        tag: Value(d.tag?.id),
        perceivedEffort: Value(d.perceivedEffort),
        gearId: Value(d.gearId),
        hideStartMeters: Value(d.hideStartMeters),
        hideEndMeters: Value(d.hideEndMeters),
      ),
    );
  }

  /// Stored track points with the distance and moving time computed during
  /// the recording, for exact re-analysis (records rebuild, crop).
  Future<List<TrackPoint>> trackPointsFor(String activityId) async {
    final rows =
        await (_db.select(_db.gpsPoints)
              ..where((t) => t.activityId.equals(activityId))
              ..orderBy([(t) => OrderingTerm.asc(t.sequence)]))
            .get();
    if (rows.isEmpty) return const [];
    final t0 = rows.first.timestamp;
    return [
      for (final r in rows)
        TrackPoint(
          point: GpsPoint(
            lat: r.lat,
            lon: r.lon,
            timestamp: r.timestamp,
            altitude: r.altitude,
            accuracy: r.accuracy,
            speed: r.speed,
            bearing: r.bearing,
          ),
          cumulativeMeters: r.cumulativeMeters,
          elapsed: r.timestamp.difference(t0),
          moving: Duration(milliseconds: r.movingMs),
        ),
    ];
  }

  /// The first and last stored fix of an activity, or null without any.
  Future<(GpsPoint, GpsPoint)?> endpointsFor(String activityId) async {
    Future<GpsPointRow?> one(OrderingMode mode) =>
        (_db.select(_db.gpsPoints)
              ..where((t) => t.activityId.equals(activityId))
              ..orderBy([
                (t) => OrderingTerm(expression: t.sequence, mode: mode),
              ])
              ..limit(1))
            .getSingleOrNull();
    final first = await one(OrderingMode.asc);
    final last = await one(OrderingMode.desc);
    if (first == null || last == null) return null;
    GpsPoint toPoint(GpsPointRow r) =>
        GpsPoint(lat: r.lat, lon: r.lon, timestamp: r.timestamp);
    return (toPoint(first), toPoint(last));
  }

  Future<List<GpsPoint>> pointsFor(String activityId) async {
    final rows =
        await (_db.select(_db.gpsPoints)
              ..where((t) => t.activityId.equals(activityId))
              ..orderBy([(t) => OrderingTerm.asc(t.sequence)]))
            .get();
    return rows
        .map(
          (r) => GpsPoint(
            lat: r.lat,
            lon: r.lon,
            timestamp: r.timestamp,
            altitude: r.altitude,
            accuracy: r.accuracy,
            speed: r.speed,
            bearing: r.bearing,
          ),
        )
        .toList();
  }

  /// Every activity's route, thinned for drawing, oldest first. Activities
  /// with fewer than two GPS points (manual entries, aborted starts) have no
  /// line to draw and are skipped.
  Future<List<ActivityTrack>> allTracks({double minSpacingMeters = 15}) async {
    final acts = await (_db.select(
      _db.activities,
    )..orderBy([(t) => OrderingTerm.asc(t.startedAt)])).get();
    final tracks = <ActivityTrack>[];
    for (final a in acts) {
      final pts = await pointsFor(a.id);
      if (pts.length < 2) continue;
      tracks.add(
        ActivityTrack(
          activityId: a.id,
          name: a.name,
          sport: SportType.fromId(a.sportType),
          startedAt: a.startedAt,
          points: downsampleTrack(pts, minSpacingMeters: minSpacingMeters),
        ),
      );
    }
    return tracks;
  }

  Future<List<RunSplit>> splitsFor(
    String activityId, {
    String unit = 'km',
  }) async {
    final rows =
        await (_db.select(_db.splits)
              ..where(
                (t) => t.activityId.equals(activityId) & t.unit.equals(unit),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.index)]))
            .get();
    return rows.map(_toSplit).toList();
  }

  RunSplit _toSplit(SplitRow r) => RunSplit(
    index: r.index,
    unit: r.unit,
    startMeters: r.startMeters,
    endMeters: r.endMeters,
    startTime: r.startTime,
    endTime: r.endTime,
    duration: Duration(milliseconds: r.durationMs),
    elevationGain: r.elevationGain,
    quality: GpsQuality.values.firstWhere(
      (q) => q.name == r.quality,
      orElse: () => GpsQuality.fair,
    ),
    isPartial: r.isPartial,
  );

  Future<List<Loop>> loopsFor(String activityId) async {
    final rows =
        await (_db.select(_db.loops)
              ..where((t) => t.activityId.equals(activityId))
              ..orderBy([(t) => OrderingTerm.asc(t.index)]))
            .get();
    return rows
        .map(
          (r) => Loop(
            index: r.index,
            startTime: r.startTime,
            endTime: r.endTime,
            startMeters: r.startMeters,
            endMeters: r.endMeters,
            duration: Duration(milliseconds: r.durationMs),
            elevationGain: r.elevationGain,
            startLat: r.startLat,
            startLon: r.startLon,
            autoDetected: r.autoDetected,
          ),
        )
        .toList();
  }

  Future<List<Lap>> lapsFor(String activityId) async {
    final rows =
        await (_db.select(_db.laps)
              ..where((t) => t.activityId.equals(activityId))
              ..orderBy([(t) => OrderingTerm.asc(t.index)]))
            .get();
    return rows
        .map(
          (r) => Lap(
            index: r.index,
            startTime: r.startTime,
            endTime: r.endTime,
            startMeters: r.startMeters,
            endMeters: r.endMeters,
            startLat: r.startLat,
            startLon: r.startLon,
            endLat: r.endLat,
            endLon: r.endLon,
            duration: Duration(milliseconds: r.durationMs),
            elevationGain: r.elevationGain,
            label: r.label,
            kind: r.kind,
            targetFast: r.targetFast,
            targetSlow: r.targetSlow,
          ),
        )
        .toList();
  }

  Future<List<Milestone>> milestonesFor(String activityId) async {
    final rows =
        await (_db.select(_db.milestones)
              ..where((t) => t.activityId.equals(activityId))
              ..orderBy([(t) => OrderingTerm.asc(t.meters)]))
            .get();
    return rows
        .map(
          (r) => Milestone(
            meters: r.meters,
            label: r.label,
            crossedAt: r.crossedAt,
            elapsed: Duration(milliseconds: r.movingMs),
            moving: Duration(milliseconds: r.movingMs),
            paceSecondsPerKm: r.paceSecondsPerKm,
            speedKmh: r.speedKmh,
            previousBestSeconds: r.previousBestSeconds,
            isPersonalRecord: r.isPersonalRecord,
          ),
        )
        .toList();
  }

  Future<void> rename(String id, String name) {
    return (_db.update(_db.activities)..where((t) => t.id.equals(id))).write(
      ActivitiesCompanion(name: Value(name)),
    );
  }

  Future<void> delete(String id) {
    return (_db.delete(_db.activities)..where((t) => t.id.equals(id))).go();
  }

  /// Total distance across all completed activities.
  Future<double> totalDistance() async {
    final rows = await _db.select(_db.activities).get();
    return rows.fold<double>(0, (sum, a) => sum + a.distanceMeters);
  }

  /// Distance per day for the last [days] days, oldest first.
  Future<List<(DateTime, double)>> weeklyVolume({int days = 7}) async {
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: days - 1));
    final rows = await (_db.select(
      _db.activities,
    )..where((t) => t.startedAt.isBiggerOrEqualValue(start))).get();

    final buckets = <DateTime, double>{};
    for (var i = 0; i < days; i++) {
      final day = start.add(Duration(days: i));
      buckets[DateTime(day.year, day.month, day.day)] = 0;
    }
    for (final a in rows) {
      final day = DateTime(
        a.startedAt.year,
        a.startedAt.month,
        a.startedAt.day,
      );
      if (buckets.containsKey(day)) {
        buckets[day] = buckets[day]! + a.distanceMeters;
      }
    }
    return buckets.entries.map((e) => (e.key, e.value)).toList();
  }

  /// Stores an in-progress session snapshot for crash recovery.
  Future<void> saveActiveSession(String id, String payload) async {
    await _db
        .into(_db.userSettings)
        .insertOnConflictUpdate(
          UserSettingsCompanion.insert(key: 'active_session', value: payload),
        );
  }

  /// Returns the persisted in-progress session, if any.
  Future<Map<String, dynamic>?> loadActiveSession() async {
    final row = await (_db.select(
      _db.userSettings,
    )..where((t) => t.key.equals('active_session'))).getSingleOrNull();
    if (row == null) return null;
    return jsonDecode(row.value) as Map<String, dynamic>;
  }

  Future<void> clearActiveSession() async {
    await (_db.delete(
      _db.userSettings,
    )..where((t) => t.key.equals('active_session'))).go();
  }

  /// Every external id already imported (`strava:…`, `file:…`).
  /// Stores strength totals on [id]. Values that are null leave what is
  /// already stored, and only empty fields are filled unless [overwrite].
  Future<void> setStrength(
    String id, {
    double? weightKg,
    int? sets,
    int? reps,
    bool overwrite = false,
  }) async {
    final row = await activityById(id);
    if (row == null) return;
    Value<T> pick<T>(T? incoming, T? stored) =>
        incoming != null && (overwrite || stored == null)
        ? Value(incoming)
        : const Value.absent();
    final update = ActivitiesCompanion(
      totalWeightKg: pick(weightKg, row.totalWeightKg),
      totalSets: pick(sets, row.totalSets),
      totalReps: pick(reps, row.totalReps),
    );
    if (!update.totalWeightKg.present &&
        !update.totalSets.present &&
        !update.totalReps.present) {
      return;
    }
    await (_db.update(
      _db.activities,
    )..where((t) => t.id.equals(id))).write(update);
  }

  /// The activity imported with [externalId], if it is still here.
  Future<String?> idForExternal(String externalId) async {
    final row =
        await (_db.selectOnly(_db.activities)
              ..addColumns([_db.activities.id])
              ..where(_db.activities.externalId.equals(externalId))
              ..limit(1))
            .getSingleOrNull();
    return row?.read(_db.activities.id);
  }

  Future<Set<String>> externalIds() async {
    final rows =
        await (_db.selectOnly(_db.activities)
              ..addColumns([_db.activities.externalId])
              ..where(_db.activities.externalId.isNotNull()))
            .get();
    return {
      for (final r in rows) r.read(_db.activities.externalId)!,
      ...await _absorbedIds(),
    };
  }

  static const _absorbedKey = 'absorbed_external_ids';

  /// External ids of activities merged into others, so importing the same
  /// file again doesn't bring them back.
  Future<Set<String>> _absorbedIds() async {
    final row = await (_db.select(
      _db.userSettings,
    )..where((t) => t.key.equals(_absorbedKey))).getSingleOrNull();
    if (row == null) return {};
    return {for (final v in jsonDecode(row.value) as List) v as String};
  }

  /// Runs [work] as one transaction, so live lists update once at the end
  /// instead of after every write (a records rebuild touches every row).
  Future<T> inTransaction<T>(Future<T> Function() work) =>
      _db.transaction(work);

  /// Remembers that [externalId] now lives inside another activity, so
  /// importing it again is skipped.
  Future<void> addAbsorbed(String externalId) async {
    final all = {...await _absorbedIds(), externalId};
    await _db
        .into(_db.userSettings)
        .insertOnConflictUpdate(
          UserSettingsCompanion.insert(
            key: _absorbedKey,
            value: jsonEncode(all.toList()..sort()),
          ),
        );
  }

  /// Activities that start within a day of [id], nearest in time first.
  Future<List<ActivityRow>> mergeCandidates(String id) async {
    final me = await activityById(id);
    if (me == null) return const [];
    final rows =
        await (_db.select(_db.activities)..where(
              (a) =>
                  a.id.equals(id).not() &
                  a.startedAt.isBetweenValues(
                    me.startedAt.subtract(const Duration(days: 1)),
                    me.startedAt.add(const Duration(days: 1)),
                  ),
            ))
            .get();
    Duration gap(ActivityRow r) => r.startedAt.difference(me.startedAt).abs();
    return rows..sort((a, b) => gap(a).compareTo(gap(b)));
  }

  /// Merges [otherIds] into [primaryId] and deletes them. Photos must be
  /// moved first (see [PhotoRepository.moveAll]); records and segments
  /// are rebuilt by the caller.
  Future<void> merge(String primaryId, List<String> otherIds) async {
    if (otherIds.isEmpty ||
        otherIds.contains(primaryId) ||
        otherIds.toSet().length != otherIds.length) {
      throw ArgumentError('Pick at least one other activity to merge');
    }
    Future<(ActivityRow, MergeInput, ActivityDetails)> load(String id) async {
      final row = await activityById(id);
      if (row == null) throw ArgumentError('No activity $id');
      final track = row.isManual
          ? const <TrackPoint>[]
          : await trackPointsFor(id);
      final input = MergeInput(
        id: id,
        start: row.startedAt,
        end:
            row.endedAt ??
            row.startedAt.add(Duration(milliseconds: row.elapsedMs)),
        track: track,
        heartRates: await heartRatesFor(id),
        distanceMeters: row.distanceMeters,
        moving: Duration(milliseconds: row.movingMs),
        calories: row.calories,
        laps: await lapsFor(id),
      );
      return (row, input, (await detailsFor(id))!);
    }

    final primary = await load(primaryId);
    final others = [for (final id in otherIds) await load(id)];
    final out = ActivityMerger.merge(primary.$2, [
      for (final o in others) o.$2,
    ]);
    final details = ActivityMerger.combineDetails(primary.$3, [
      for (final o in others) o.$3,
    ]);
    final strength = [primary.$1, for (final o in others) o.$1]
        .where(
          (r) =>
              r.totalWeightKg != null ||
              r.totalSets != null ||
              r.totalReps != null,
        )
        .firstOrNull;
    final absorbed = {
      ...await _absorbedIds(),
      for (final o in others) ?o.$1.externalId,
    };

    await _db.transaction(() async {
      final elapsed = out.end.difference(out.start);
      final km = out.distanceMeters / 1000;
      final movingMs = out.moving.inMilliseconds;
      var summary = ActivitiesCompanion(
        startedAt: Value(out.start),
        endedAt: Value(out.end),
        distanceMeters: Value(out.distanceMeters),
        elapsedMs: Value(elapsed.inMilliseconds),
        movingMs: Value(movingMs),
        avgPaceSecondsPerKm: Value(km > 0 ? movingMs / 1000 / km : 0),
        avgSpeedKmh: Value(movingMs > 0 ? km / (movingMs / 3600000) : 0),
        calories: Value(
          out.calories > 0
              ? out.calories
              : Fmt.calories(out.distanceMeters, out.moving),
        ),
        // Strength totals come whole from one activity, never summed: two
        // records of one session would double them.
        totalWeightKg: Value(strength?.totalWeightKg),
        totalSets: Value(strength?.totalSets),
        totalReps: Value(strength?.totalReps),
        description: Value(details.description),
        privateNotes: Value(details.privateNotes),
        tag: Value(details.tag?.id),
        perceivedEffort: Value(details.perceivedEffort),
        gearId: Value(details.gearId),
      );

      if (out.track.isNotEmpty) {
        final track = TrackBuilder()..restoreAnnotated(out.track);
        const splitter = SplitsEngine();
        final kmSplits = splitter.compute(
          track,
          unitMeters: 1000,
          unitLabel: 'km',
        );
        final mileSplits = splitter.compute(
          track,
          unitMeters: Distances.mile,
          unitLabel: 'mi',
        );
        final usable = kmSplits.where((s) => s.distanceMeters > 100);
        // Climb, heights and top speed per piece, so the gap between
        // pieces counts for none of them.
        var climb = 0.0, top = 0.0;
        double? maxElev, minElev;
        for (var i = 0; i < out.pieceStarts.length; i++) {
          final from = out.pieceStarts[i];
          final to = i + 1 < out.pieceStarts.length
              ? out.pieceStarts[i + 1]
              : out.track.length;
          final piece = TrackBuilder()
            ..restore([for (final p in out.track.sublist(from, to)) p.point]);
          if (piece.points.isNotEmpty) climb += piece.points.last.elevationGain;
          if (piece.maxSpeedKmh > top) top = piece.maxSpeedKmh;
          final hi = piece.maxElevation, lo = piece.minElevation;
          if (maxElev == null || hi > maxElev) maxElev = hi;
          if (minElev == null || lo < minElev) minElev = lo;
        }
        final hr = HeartStats.of(out.heartRates);
        final keepLoops =
            !out.joined &&
            out.baseIds.length == 1 &&
            out.baseIds.single == primaryId;
        summary = summary.copyWith(
          bestPaceSecondsPerKm: Value(track.bestPace()),
          fastestSplitSecondsPerKm: Value(
            usable.isEmpty
                ? 0.0
                : usable
                      .map((s) => s.paceSecondsPerKm)
                      .reduce((a, b) => a < b ? a : b),
          ),
          elevationGain: Value(climb),
          maxElevation: Value(maxElev ?? 0),
          minElevation: Value(minElev ?? 0),
          maxSpeedKmh: Value(top),
          avgHeartRate: Value(hr?.$1),
          maxHeartRate: Value(hr?.$2),
          pointCount: Value(out.track.length),
          milestoneCount: const Value(0),
          boundsJson: Value(_boundsJson(out.track)),
          isManual: const Value(false),
        );
        await (_db.delete(
          _db.gpsPoints,
        )..where((t) => t.activityId.equals(primaryId))).go();
        await _insertPoints(primaryId, out.track, heartRates: out.heartRates);
        await (_db.delete(
          _db.splits,
        )..where((t) => t.activityId.equals(primaryId))).go();
        await _insertSplits(primaryId, [...kmSplits, ...mileSplits]);
        await (_db.delete(
          _db.milestones,
        )..where((t) => t.activityId.equals(primaryId))).go();
        await (_db.delete(
          _db.laps,
        )..where((t) => t.activityId.equals(primaryId))).go();
        await _insertLaps(primaryId, out.laps);
        if (!keepLoops) {
          await (_db.delete(
            _db.loops,
          )..where((t) => t.activityId.equals(primaryId))).go();
          summary = summary.copyWith(loopCount: const Value(0));
        }
      }
      await (_db.update(
        _db.activities,
      )..where((t) => t.id.equals(primaryId))).write(summary);

      // Keep the weather from another when this one has none.
      final hasWeather = await (_db.select(
        _db.activityWeather,
      )..where((w) => w.activityId.equals(primaryId))).getSingleOrNull();
      if (hasWeather == null) {
        for (final id in otherIds) {
          final moved =
              await (_db.update(
                _db.activityWeather,
              )..where((w) => w.activityId.equals(id))).write(
                ActivityWeatherCompanion(activityId: Value(primaryId)),
              );
          if (moved > 0) break;
        }
      }

      if (absorbed.isNotEmpty) {
        await _db
            .into(_db.userSettings)
            .insertOnConflictUpdate(
              UserSettingsCompanion.insert(
                key: _absorbedKey,
                value: jsonEncode(absorbed.toList()..sort()),
              ),
            );
      }
      await (_db.delete(
        _db.activities,
      )..where((t) => t.id.isIn(otherIds))).go();
    });
  }

  /// When each activity started, how long it lasted and its sport, for
  /// spotting an import that duplicates something already here.
  Future<List<ActivitySpan>> spans() async {
    final rows =
        await (_db.selectOnly(_db.activities)..addColumns([
              _db.activities.id,
              _db.activities.startedAt,
              _db.activities.elapsedMs,
              _db.activities.sportType,
            ]))
            .get();
    return [
      for (final r in rows)
        ActivitySpan(
          r.read(_db.activities.startedAt)!,
          Duration(milliseconds: r.read(_db.activities.elapsedMs) ?? 0),
          SportType.fromId(r.read(_db.activities.sportType)),
          id: r.read(_db.activities.id),
        ),
    ];
  }

  /// Best efforts of [minMeters] or more from activities started on or
  /// after [from], for fitness estimates.
  Future<List<EffortSample>> effortsSince(
    DateTime from, {
    double minMeters = 3000,
  }) async {
    final q =
        _db.select(_db.bestEfforts).join([
          innerJoin(
            _db.activities,
            _db.activities.id.equalsExp(_db.bestEfforts.activityId),
          ),
        ])..where(
          _db.bestEfforts.distanceMeters.isBiggerOrEqualValue(minMeters) &
              _db.activities.startedAt.isBiggerOrEqualValue(from),
        );
    return [
      for (final r in await q.get())
        EffortSample(
          meters: r.readTable(_db.bestEfforts).distanceMeters,
          time: Duration(seconds: r.readTable(_db.bestEfforts).seconds),
          date: r.readTable(_db.activities).startedAt,
          activityId: r.readTable(_db.activities).id,
        ),
    ];
  }
}

/// An activity's time span and sport.
class ActivitySpan {
  const ActivitySpan(this.start, this.elapsed, this.sport, {this.id});
  final DateTime start;
  final Duration elapsed;
  final SportType sport;

  /// The activity, when known.
  final String? id;
}
