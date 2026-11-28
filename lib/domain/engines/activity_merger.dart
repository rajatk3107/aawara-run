import '../models/activity.dart';
import '../models/activity_details.dart';
import '../models/gps_point.dart';
import 'heart_rate.dart';

/// One activity going into a merge.
class MergeInput {
  const MergeInput({
    required this.id,
    required this.start,
    required this.end,
    this.track = const [],
    this.heartRates = const [],
    this.distanceMeters = 0,
    this.moving = Duration.zero,
    this.calories = 0,
    this.laps = const [],
  });

  final String id;
  final DateTime start;
  final DateTime end;

  /// The recorded track; empty for manual entries.
  final List<TrackPoint> track;

  /// Heart rate per track point (may be shorter or empty).
  final List<int?> heartRates;
  final double distanceMeters;
  final Duration moving;
  final int calories;
  final List<Lap> laps;

  bool get hasTrack => track.length >= 2;
  Duration get length => end.difference(start);
}

/// The combined activity's track and numbers.
class MergeOutput {
  const MergeOutput({
    required this.track,
    required this.heartRates,
    required this.laps,
    required this.start,
    required this.end,
    required this.distanceMeters,
    required this.moving,
    required this.calories,
    required this.joined,
    this.pieceStarts = const [],
    this.baseIds = const [],
  });

  final List<TrackPoint> track;
  final List<int?> heartRates;
  final List<Lap> laps;
  final DateTime start;
  final DateTime end;
  final double distanceMeters;
  final Duration moving;
  final int calories;

  /// True when separate pieces were joined end to end (not just
  /// duplicates of one activity).
  final bool joined;

  /// Index in [track] where each piece starts (the first is 0).
  final List<int> pieceStarts;

  /// Which activity's track each piece is.
  final List<String> baseIds;
}

/// Combines activities: duplicates of the same effort (overlapping in
/// time) collapse to the best track, and separate pieces join in order.
abstract final class ActivityMerger {
  /// Starts this close together are the same effort.
  static const sameStart = Duration(minutes: 2);

  /// Whether [a] and [b] are the same effort: they start within 2 minutes
  /// of each other, or overlap for at least half of the shorter one.
  static bool overlaps(MergeInput a, MergeInput b) {
    if (a.start.difference(b.start).abs() <= sameStart) {
      return true;
    }
    final shorter = a.length < b.length ? a.length : b.length;
    if (shorter <= Duration.zero) return false;
    final from = a.start.isAfter(b.start) ? a.start : b.start;
    final to = a.end.isBefore(b.end) ? a.end : b.end;
    return to.difference(from) * 2 >= shorter;
  }

  static MergeOutput merge(MergeInput primary, List<MergeInput> others) {
    final all = [primary, ...others]
      ..sort((a, b) => a.start.compareTo(b.start));

    // Group overlapping activities (duplicates); groups are the pieces.
    final groups = <List<MergeInput>>[];
    for (final a in all) {
      final current = groups.isEmpty ? null : groups.last;
      if (current != null && current.any((m) => overlaps(m, a))) {
        current.add(a);
      } else {
        groups.add([a]);
      }
    }

    final anyTrack = all.any((a) => a.hasTrack);
    if (!anyTrack) return _manual(groups);

    final pieces = <_Piece>[
      for (final g in groups)
        if (g.any((m) => m.hasTrack)) _piece(g, primary.id),
    ];
    return _join(pieces);
  }

  /// All manual: each group keeps its longest entry; groups add up.
  static MergeOutput _manual(List<List<MergeInput>> groups) {
    var meters = 0.0;
    var moving = Duration.zero;
    var calories = 0;
    for (final g in groups) {
      // The longest entry; on a tie, the one with more distance.
      final longest = g.reduce(
        (a, b) =>
            b.moving > a.moving ||
                (b.moving == a.moving && b.distanceMeters > a.distanceMeters)
            ? b
            : a,
      );
      meters += longest.distanceMeters;
      moving += longest.moving;
      calories += g.map((m) => m.calories).reduce((a, b) => a > b ? a : b);
    }
    final flat = groups.expand((g) => g).toList();
    return MergeOutput(
      track: const [],
      heartRates: const [],
      laps: const [],
      start: flat.map((m) => m.start).reduce((a, b) => a.isBefore(b) ? a : b),
      end: flat.map((m) => m.end).reduce((a, b) => a.isAfter(b) ? a : b),
      distanceMeters: meters,
      moving: moving,
      calories: calories,
      joined: groups.length > 1,
    );
  }

  /// One duplicate group: the track with the most points (the primary on a
  /// tie), with heart rate filled from the others by time.
  static _Piece _piece(List<MergeInput> group, String primaryId) {
    final withTrack = group.where((m) => m.hasTrack).toList();
    var base = withTrack.first;
    for (final m in withTrack.skip(1)) {
      if (m.track.length > base.track.length ||
          (m.track.length == base.track.length && m.id == primaryId)) {
        base = m;
      }
    }
    final samples = <(DateTime, int)>[
      for (final m in group)
        if (m != base)
          for (var i = 0; i < m.track.length && i < m.heartRates.length; i++)
            if (m.heartRates[i] case final bpm?) (m.track[i].timestamp, bpm),
    ];
    final filled = alignHeartRate([
      for (final p in base.track) p.timestamp,
    ], samples);
    final hr = [
      for (var i = 0; i < base.track.length; i++)
        (i < base.heartRates.length ? base.heartRates[i] : null) ?? filled[i],
    ];
    return _Piece(
      base.id,
      base.track,
      hr,
      base.laps,
      group.map((m) => m.calories).reduce((a, b) => a > b ? a : b),
    );
  }

  /// Pieces end to end: distance, moving time and climb continue from the
  /// previous piece; the gap between them counts for none of them.
  static MergeOutput _join(List<_Piece> pieces) {
    final start = pieces.first.track.first.timestamp;
    final track = <TrackPoint>[];
    final hr = <int?>[];
    final laps = <Lap>[];
    var meters = 0.0, climb = 0.0;
    var moving = Duration.zero;
    var calories = 0;
    final starts = <int>[];
    for (final piece in pieces) {
      starts.add(track.length);
      final first = piece.track.first;
      final offMeters = meters - first.cumulativeMeters;
      final offMoving = moving - first.moving;
      final offClimb = climb - first.elevationGain;
      for (final p in piece.track) {
        track.add(
          TrackPoint(
            point: p.point,
            cumulativeMeters: p.cumulativeMeters + offMeters,
            elapsed: p.timestamp.difference(start),
            moving: p.moving + offMoving,
            elevationGain: p.elevationGain + offClimb,
          ),
        );
      }
      hr.addAll(piece.heartRates);
      for (final l in piece.laps) {
        laps.add(
          Lap(
            index: laps.length,
            startTime: l.startTime,
            endTime: l.endTime,
            startMeters: l.startMeters + offMeters,
            endMeters: l.endMeters + offMeters,
            startLat: l.startLat,
            startLon: l.startLon,
            endLat: l.endLat,
            endLon: l.endLon,
            duration: l.duration,
            elevationGain: l.elevationGain,
            label: l.label,
            kind: l.kind,
            targetFast: l.targetFast,
            targetSlow: l.targetSlow,
          ),
        );
      }
      meters = track.last.cumulativeMeters;
      moving = track.last.moving;
      climb = track.last.elevationGain;
      calories += piece.calories;
    }
    return MergeOutput(
      track: track,
      heartRates: hr,
      laps: laps,
      start: start,
      end: track.last.timestamp,
      distanceMeters: meters,
      moving: moving,
      calories: calories,
      joined: pieces.length > 1,
      pieceStarts: starts,
      baseIds: [for (final p in pieces) p.id],
    );
  }

  /// The primary's details, filled from the others: their distinct text
  /// is added after its own, and missing tag, effort and gear are taken
  /// from the first that has them.
  static ActivityDetails combineDetails(
    ActivityDetails primary,
    List<ActivityDetails> others,
  ) {
    String? join(String? own, Iterable<String?> more) {
      final parts = <String>[];
      for (final t in [own, ...more]) {
        final s = t?.trim() ?? '';
        if (s.isNotEmpty && !parts.contains(s)) parts.add(s);
      }
      return parts.isEmpty ? null : parts.join('\n\n');
    }

    T? first<T>(T? own, T? Function(ActivityDetails) pick) =>
        own ??
        others.map(pick).firstWhere((v) => v != null, orElse: () => null);

    return ActivityDetails(
      name: primary.name,
      sport: primary.sport,
      description: join(primary.description, others.map((d) => d.description)),
      privateNotes: join(
        primary.privateNotes,
        others.map((d) => d.privateNotes),
      ),
      tag: first(primary.tag, (d) => d.tag),
      perceivedEffort: first(primary.perceivedEffort, (d) => d.perceivedEffort),
      gearId: first(primary.gearId, (d) => d.gearId),
      hideStartMeters: primary.hideStartMeters,
      hideEndMeters: primary.hideEndMeters,
    );
  }
}

class _Piece {
  const _Piece(this.id, this.track, this.heartRates, this.laps, this.calories);

  final String id;
  final List<TrackPoint> track;
  final List<int?> heartRates;
  final List<Lap> laps;
  final int calories;
}
