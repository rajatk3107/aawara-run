import '../models/activity.dart';
import '../models/distances.dart';
import 'track_builder.dart';

/// Detects milestone crossings during a run.
///
/// Milestones fire the moment the distance threshold is crossed — never at
/// activity completion — and each distance fires at most once per activity.
class MilestoneEngine {
  MilestoneEngine({
    List<MilestoneSpec>? specs,
    this.includeWholeKm = true,
    this.includeWholeMile = true,
  }) : _specs = specs ?? Distances.defaultMilestones;

  final List<MilestoneSpec> _specs;
  final bool includeWholeKm;
  final bool includeWholeMile;

  final Set<int> _fired = {};
  final List<Milestone> _milestones = [];

  List<Milestone> get milestones => List.unmodifiable(_milestones);

  void reset() {
    _fired.clear();
    _milestones.clear();
  }

  /// Returns milestones newly crossed since the last call.
  ///
  /// [bestTimes] maps rounded metres to the best known time in seconds, used
  /// to annotate PR status and deltas.
  List<Milestone> update(
    TrackBuilder track, {
    Map<int, int> bestTimes = const {},
  }) {
    final total = track.distanceMeters;
    if (total <= 0) return const [];

    final ladder = Distances.expandMilestones(
      total,
      base: _specs,
      includeWholeKm: includeWholeKm,
      includeWholeMile: includeWholeMile,
    );

    final crossed = <Milestone>[];
    for (final spec in ladder) {
      final key = spec.meters.round();
      if (_fired.contains(key)) continue;
      if (total < spec.meters) continue;

      final crossing = track.crossingAt(spec.meters);
      if (crossing == null) continue;

      final seconds = crossing.moving.inSeconds;
      final pace = seconds / (spec.meters / 1000.0);
      final speed = (spec.meters / 1000.0) / (seconds / 3600.0);

      final previousBest = bestTimes[key];
      final isPr = previousBest == null || seconds < previousBest;

      final milestone = Milestone(
        meters: spec.meters,
        label: spec.label,
        crossedAt: crossing.timestamp,
        elapsed: crossing.timestamp.difference(track.startTime!),
        moving: crossing.moving,
        paceSecondsPerKm: pace,
        speedKmh: speed,
        previousBestSeconds: previousBest,
        isPersonalRecord: isPr,
      );

      _fired.add(key);
      _milestones.add(milestone);
      crossed.add(milestone);
    }

    return crossed;
  }

  /// The next milestone the runner has not yet reached.
  MilestoneSpec nextMilestone(double currentMeters) {
    final ladder = Distances.expandMilestones(
      currentMeters + 1000,
      base: _specs,
      includeWholeKm: includeWholeKm,
      includeWholeMile: includeWholeMile,
    );
    for (final spec in ladder) {
      if (spec.meters > currentMeters + 0.5) return spec;
    }
    return MilestoneSpec(currentMeters + 1000, 'NEXT');
  }
}
