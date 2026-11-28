import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../screens/segment_screen.dart';
import 'common.dart';

/// "Best time", "2nd of 4", "11th of 20".
String rankText(int rank, int total) {
  if (rank == 1) return 'Best time';
  final mod100 = rank % 100;
  final suffix = mod100 >= 11 && mod100 <= 13
      ? 'th'
      : switch (rank % 10) {
          1 => 'st',
          2 => 'nd',
          3 => 'rd',
          _ => 'th',
        };
  return '$rank$suffix of $total';
}

/// The segments this activity covered, with its time and rank on each.
class SegmentsSection extends ConsumerWidget {
  const SegmentsSection({super.key, required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final efforts =
        ref.watch(activitySegmentsProvider(activityId)).valueOrNull ?? const [];
    if (efforts.isEmpty) return const SizedBox.shrink();
    return Padding(
      key: const Key('activity-segments'),
      padding: const EdgeInsets.only(bottom: AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: 'Segments (${efforts.length})'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  for (final e in efforts)
                    ListTile(
                      dense: true,
                      leading: Icon(
                        e.isBest
                            ? Icons.emoji_events_rounded
                            : Icons.timeline_rounded,
                        color: e.isBest
                            ? AppColors.lime
                            : AppColors.textSecondary,
                      ),
                      title: Text(e.segment.name),
                      subtitle: Text(rankText(e.rank, e.total)),
                      trailing: Text(
                        Fmt.duration(e.elapsed),
                        style: AppText.metric(size: 18),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              SegmentScreen(segmentId: e.segment.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Progress tab: your segments and their best times.
class SegmentsCard extends ConsumerWidget {
  const SegmentsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(segmentsProvider).valueOrNull ?? const [];
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    return AppCard(
      key: const Key('segments-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SEGMENTS', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          if (all.isEmpty)
            Text(
              'Time a favourite stretch on every run: open a run and tap '
              'the segment button on its map.',
              style: AppText.caption,
            )
          else
            for (final (segment, best, count) in all)
              InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SegmentScreen(segmentId: segment.id),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(segment.name, style: AppText.bodyStrong),
                            Text(
                              '${Fmt.distance(segment.meters, useMiles: useMiles)} '
                              '${Fmt.unitLabelLower(useMiles: useMiles)} · '
                              '$count ${count == 1 ? 'run' : 'runs'}',
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        best == null ? '—' : Fmt.duration(best),
                        style: AppText.metric(size: 18),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
