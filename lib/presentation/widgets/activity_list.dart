import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import 'activity_feed_card.dart';
import 'common.dart';
import '../../domain/models/activity_details.dart';
import '../../domain/models/activity_filter.dart';
import '../../domain/models/sport.dart';

/// Every activity as a sliver list of cards, newest first, with the
/// rename / delete menu. Shared by the History screen and the You tab.
class ActivityListSliver extends ConsumerWidget {
  const ActivityListSliver({
    super.key,
    this.filter = const ActivityFilter(),
    this.onClearFilters,
  });

  final ActivityFilter filter;
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(activitiesProvider);
    final settings = ref.watch(settingsProvider).valueOrNull;
    final useMiles = settings?.useMiles ?? false;
    final now = ref.watch(clockProvider)();
    return activities.when(
      data: (all) {
        final rows = filter.isActive
            ? [
                for (final r in all)
                  if (filter.matches(
                    name: r.name,
                    description: r.description,
                    sport: SportType.fromId(r.sportType),
                    distanceMeters: r.distanceMeters,
                    startedAt: r.startedAt,
                    tag: ActivityTag.fromId(r.tag),
                    now: now,
                    useMiles: useMiles,
                  ))
                    r,
              ]
            : all;
        if (all.isNotEmpty && rows.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.xxl),
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 40,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: AppSpace.md),
                  Text('No activities match', style: AppText.title),
                  const SizedBox(height: AppSpace.lg),
                  GhostButton(
                    label: 'Clear filters',
                    height: 40,
                    onPressed: onClearFilters,
                  ),
                ],
              ),
            ),
          );
        }
        if (rows.isEmpty) {
          return const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.timeline_rounded,
              title: 'No activities',
              message: 'Recorded runs are stored locally on this device.',
            ),
          );
        }
        return SliverList.separated(
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
          itemBuilder: (context, i) =>
              ActivityFeedCard(activity: rows[i], useMiles: useMiles),
        );
      },
      loading: () => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.lime,
            ),
          ),
        ),
      ),
      error: (e, _) => SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text('$e', style: AppText.caption)),
      ),
    );
  }
}
