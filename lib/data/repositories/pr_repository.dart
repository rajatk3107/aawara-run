import 'package:drift/drift.dart';

import '../../domain/engines/pr_engine.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/distances.dart';
import '../database/app_database.dart';

/// Persistence for personal records and their change history.
class PrRepository {
  PrRepository(this._db);

  final AppDatabase _db;

  /// Current PR for every configured distance.
  Future<List<PersonalRecord>> all() async {
    final rows = await (_db.select(
      _db.personalRecords,
    )..orderBy([(t) => OrderingTerm.asc(t.distanceMeters)])).get();
    return rows.map(_toRecord).toList();
  }

  Stream<List<PersonalRecord>> watchAll() {
    return (_db.select(_db.personalRecords)
          ..orderBy([(t) => OrderingTerm.asc(t.distanceMeters)]))
        .watch()
        .map((rows) => rows.map(_toRecord).toList());
  }

  PersonalRecord _toRecord(PersonalRecordRow r) => PersonalRecord(
    distanceMeters: r.distanceMeters,
    label: r.label,
    bestSeconds: r.bestSeconds,
    achievedAt: r.achievedAt,
    activityId: r.activityId,
    previousBestSeconds: r.previousBestSeconds,
    previousAchievedAt: r.previousAchievedAt,
    startMetersInActivity: r.startMetersInActivity,
  );

  /// Best known time per distance, keyed by rounded metres.
  Future<Map<int, int>> bestTimes() async {
    final rows = await _db.select(_db.personalRecords).get();
    return {for (final r in rows) r.distanceMeters.round(): r.bestSeconds};
  }

  /// Applies a set of efforts, updating PRs and appending history.
  ///
  /// Returns the records that improved. Runs in a single transaction so a
  /// crash cannot leave PRs and history out of sync.
  Future<List<PersonalRecord>> applyEfforts({
    required String activityId,
    required DateTime achievedAt,
    required Map<double, Effort> efforts,
  }) async {
    final improved = <PersonalRecord>[];

    await _db.transaction(() async {
      for (final entry in efforts.entries) {
        final meters = entry.key;
        final effort = entry.value;
        final seconds = effort.seconds;
        if (seconds <= 0) continue;

        final existing = await (_db.select(
          _db.personalRecords,
        )..where((t) => t.distanceMeters.equals(meters))).getSingleOrNull();

        if (existing != null && existing.bestSeconds <= seconds) continue;

        final label = Distances.labelFor(meters);
        final previousBest = existing?.bestSeconds;
        final previousAt = existing?.achievedAt;

        await _db
            .into(_db.personalRecords)
            .insert(
              PersonalRecordsCompanion.insert(
                distanceMeters: meters,
                label: label,
                bestSeconds: seconds,
                achievedAt: achievedAt,
                activityId: activityId,
                previousBestSeconds: Value(previousBest),
                previousAchievedAt: Value(previousAt),
                startMetersInActivity: Value(effort.startMeters),
              ),
              mode: InsertMode.insertOrReplace,
            );

        await _db
            .into(_db.personalRecordHistory)
            .insert(
              PersonalRecordHistoryCompanion.insert(
                distanceMeters: meters,
                label: label,
                bestSeconds: seconds,
                previousBestSeconds: Value(previousBest),
                achievedAt: achievedAt,
                activityId: activityId,
                improvementSeconds: Value(
                  previousBest == null ? null : previousBest - seconds,
                ),
              ),
            );

        improved.add(
          PersonalRecord(
            distanceMeters: meters,
            label: label,
            bestSeconds: seconds,
            achievedAt: achievedAt,
            activityId: activityId,
            previousBestSeconds: previousBest,
            previousAchievedAt: previousAt,
            startMetersInActivity: effort.startMeters,
          ),
        );
      }
    });

    return improved;
  }

  /// Every PR ever set (all distances), newest first.
  Future<List<PersonalRecord>> allHistory() async {
    final rows = await (_db.select(
      _db.personalRecordHistory,
    )..orderBy([(t) => OrderingTerm.desc(t.achievedAt)])).get();
    return [
      for (final r in rows)
        PersonalRecord(
          distanceMeters: r.distanceMeters,
          label: r.label,
          bestSeconds: r.bestSeconds,
          achievedAt: r.achievedAt,
          activityId: r.activityId,
          previousBestSeconds: r.previousBestSeconds,
        ),
    ];
  }

  /// Full change history for a distance, newest first.
  Future<List<PersonalRecord>> history(double distanceMeters) async {
    final rows =
        await (_db.select(_db.personalRecordHistory)
              ..where((t) => t.distanceMeters.equals(distanceMeters))
              ..orderBy([(t) => OrderingTerm.desc(t.achievedAt)]))
            .get();
    return rows
        .map(
          (r) => PersonalRecord(
            distanceMeters: r.distanceMeters,
            label: r.label,
            bestSeconds: r.bestSeconds,
            achievedAt: r.achievedAt,
            activityId: r.activityId,
            previousBestSeconds: r.previousBestSeconds,
          ),
        )
        .toList();
  }

  /// Recomputes every PR from stored activities.
  ///
  /// Used by the "rebuild records" maintenance action and after a restore.
  static const _versionKey = 'records_version';

  /// Which records format this database was last rebuilt with (0 = never).
  Future<int> recordsVersion() async {
    final row = await (_db.select(
      _db.userSettings,
    )..where((s) => s.key.equals(_versionKey))).getSingleOrNull();
    return int.tryParse(row?.value ?? '') ?? 0;
  }

  Future<void> setRecordsVersion(int version) => _db
      .into(_db.userSettings)
      .insertOnConflictUpdate(
        UserSettingsCompanion.insert(key: _versionKey, value: '$version'),
      );

  /// Whether any record points at an activity that no longer exists.
  Future<bool> hasOrphanRecords() async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS n FROM personal_records p '
          'WHERE NOT EXISTS (SELECT 1 FROM activities a WHERE a.id = p.activity_id)',
          readsFrom: {_db.personalRecords, _db.activities},
        )
        .getSingle();
    return row.read<int>('n') > 0;
  }

  Future<void> clear() async {
    await _db.transaction(() async {
      await _db.delete(_db.personalRecords).go();
      await _db.delete(_db.personalRecordHistory).go();
    });
  }
}
