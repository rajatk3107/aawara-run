import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/engines/year_in_review.dart';
import '../domain/models/gps_point.dart';
import 'providers.dart';

/// A year in review with what the cards need besides the numbers.
class YearReview {
  const YearReview({
    required this.stats,
    required this.longestName,
    required this.placeTracks,
  });

  final YearStats stats;
  final String? longestName;

  /// The latest track from each place, by activity id.
  final Map<String, List<TrackPoint>> placeTracks;
}

/// One calendar year; null when it has no activities.
final yearReviewProvider = FutureProvider.autoDispose.family<YearReview?, int>((
  ref,
  year,
) async {
  final facts = await ref.watch(factsProvider.future);
  final activities = ref.watch(activityRepositoryProvider);
  final prs = await ref.watch(prRepositoryProvider).allHistory();
  final trophies = await ref.watch(trophyCaseProvider.future);
  final stats = YearInReview.compute(
    year: year,
    facts: facts,
    prs: [for (final p in prs) (p.achievedAt, p.label, p.bestSeconds)],
    trophies: [
      for (final t in trophies.trophies)
        if (t.earnedAt != null) (t.earnedAt!, t.def.title),
    ],
    starts: await activities.startPoints(year),
  );
  if (stats == null) return null;
  final longest = stats.longest;
  final tracks = <String, List<TrackPoint>>{};
  for (final p in stats.places) {
    tracks[p.latestActivityId] = await ref.watch(
      activityTrackProvider(p.latestActivityId).future,
    );
  }
  return YearReview(
    stats: stats,
    longestName: longest == null
        ? null
        : (await activities.activityById(longest.$1))?.name,
    placeTracks: tracks,
  );
});

/// Years that have activities, newest first.
final reviewYearsProvider = FutureProvider.autoDispose<List<int>>(
  (ref) async => YearInReview.years(await ref.watch(factsProvider.future)),
);

/// The year Progress offers: this year in December, last year in January.
int? featuredReviewYear(DateTime now) => switch (now.month) {
  12 => now.year,
  1 => now.year - 1,
  _ => null,
};
