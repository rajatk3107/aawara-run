import '../data/repositories/activity_repository.dart';
import '../data/repositories/photo_repository.dart';
import '../data/repositories/pr_repository.dart';
import '../domain/engines/pr_engine.dart';
import '../domain/engines/track_builder.dart';
import '../domain/models/activity.dart';
import '../domain/models/activity_details.dart';
import '../domain/models/distances.dart';
import '../domain/models/sport.dart';

/// Recomputes every best effort and personal record from stored GPS points.
///
/// Activities are replayed oldest first and ranked against what came before
/// them, exactly as a live recording is, so a rebuild reproduces the same
/// PRs, ranks and captions. Used by Settings › Rebuild records and after a
/// crop changes an activity's track.
class RecordsService {
  RecordsService({required this.activities, required this.prs, this.photos});

  final ActivityRepository activities;
  final PrRepository prs;

  /// Deletes photo files with their activity when set.
  final PhotoRepository? photos;

  /// Returns how many runs were replayed.
  /// [onProgress] gets (activities done, total) after each one.
  Future<int> rebuildAll({
    List<double> customDistances = const [],
    void Function(int done, int total)? onProgress,
  }) =>
      activities.inTransaction(() => _rebuildAll(customDistances, onProgress));

  Future<int> _rebuildAll(
    List<double> customDistances,
    void Function(int done, int total)? onProgress,
  ) async {
    await activities.clearAllBestEfforts();
    await prs.clear();

    final distances = _distances(customDistances);
    final engine = PrEngine();
    final rows = await activities.allActivities()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));

    var replayed = 0;
    var done = 0;
    onProgress?.call(0, rows.length);
    for (final a in rows) {
      // Reported at the top so every `continue` below still counts.
      if (done > 0) onProgress?.call(done, rows.length);
      done++;
      final sport = SportType.fromId(a.sportType);
      if (!sport.countsTowardRunRecords || a.isManual) {
        await activities.setNewPrCount(a.id, 0);
        continue;
      }
      final points = await activities.trackPointsFor(a.id);
      if (points.length < 2) continue;

      final track = TrackBuilder()..restoreAnnotated(points);
      final efforts = engine.allEfforts(track, distances: distances);
      replayed++;
      if (efforts.isEmpty) {
        await activities.setNewPrCount(a.id, 0);
        continue;
      }

      final previous = await prs.bestTimes();
      final ranks = await activities.ranksForEfforts({
        for (final e in efforts.entries) e.key: e.value.seconds,
      });
      final improved = await prs.applyEfforts(
        activityId: a.id,
        achievedAt: a.endedAt ?? a.startedAt,
        efforts: efforts,
      );
      final best = [
        for (final e in efforts.entries)
          BestEffort(
            distanceMeters: e.key,
            label: Distances.labelFor(e.key),
            seconds: e.value.seconds,
            rank: ranks[e.key],
            previousBestSeconds: previous[e.key.round()],
          ),
      ]..sort((x, y) => x.distanceMeters.compareTo(y.distanceMeters));
      await activities.replaceBestEfforts(a.id, best);
      await activities.setNewPrCount(a.id, improved.length);
    }
    onProgress?.call(rows.length, rows.length);
    return replayed;
  }

  /// Bump when the PR ladder or the effort maths change, so every existing
  /// install rebuilds its records once after updating.
  static const int recordsVersion = 1;

  /// Rebuilds records if this database predates [recordsVersion] or holds a
  /// record for a run that no longer exists (older builds deleted runs
  /// without touching their records). Returns whether it rebuilt.
  Future<bool> ensureConsistent({
    List<double> customDistances = const [],
    void Function(int done, int total)? onProgress,
  }) async {
    final stale = await prs.recordsVersion() < recordsVersion;
    if (!stale && !await prs.hasOrphanRecords()) return false;
    await rebuildAll(customDistances: customDistances, onProgress: onProgress);
    await prs.setRecordsVersion(recordsVersion);
    return true;
  }

  /// Deletes an activity. If it counted toward records, they're rebuilt so
  /// a PR it held falls back to the next-best effort.
  Future<void> deleteActivity(
    String id, {
    List<double> customDistances = const [],
    void Function(int done, int total)? onProgress,
  }) async {
    final row = await activities.activityById(id);
    await activities.delete(id);
    await photos?.deleteFilesFor(id);
    if (row != null &&
        !row.isManual &&
        SportType.fromId(row.sportType).countsTowardRunRecords) {
      await rebuildAll(
        customDistances: customDistances,
        onProgress: onProgress,
      );
    }
  }

  /// Saves edited details. Records are rebuilt when the sport change moves
  /// the activity into or out of run records (say, a run marked as a ride).
  Future<void> updateDetails(
    String id,
    ActivityDetails details, {
    List<double> customDistances = const [],
    void Function(int done, int total)? onProgress,
  }) async {
    final before = await activities.detailsFor(id);
    await activities.updateDetails(id, details);
    if (before != null &&
        before.sport.countsTowardRunRecords !=
            details.sport.countsTowardRunRecords) {
      await rebuildAll(
        customDistances: customDistances,
        onProgress: onProgress,
      );
    }
  }

  static List<PrDistance> _distances(List<double> custom) {
    final out = <PrDistance>[...Distances.defaultPrDistances];
    final seen = out.map((d) => d.meters.round()).toSet();
    for (final m in custom) {
      if (m > 0 && seen.add(m.round())) {
        out.add(PrDistance(m, Distances.labelFor(m)));
      }
    }
    return out..sort((a, b) => a.meters.compareTo(b.meters));
  }
}
