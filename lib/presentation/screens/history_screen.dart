import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../widgets/common.dart';
import '../widgets/route_map.dart';
import 'activity_detail_screen.dart';

/// Local run history with per-entry actions.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(activitiesProvider);
    final settings = ref.watch(settingsProvider).valueOrNull;
    final useMiles = settings?.useMiles ?? false;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ACTIVITY HISTORY', style: AppText.sectionTitle),
                  const SizedBox(height: 6),
                  Text(
                    'All runs',
                    style: AppText.title.copyWith(
                      fontSize: 26,
                      letterSpacing: -0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
          activities.when(
            data: (rows) {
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
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                sliver: SliverList.separated(
                  itemCount: rows.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpace.md),
                  itemBuilder: (context, i) => _HistoryTile(
                    activity: rows[i],
                    useMiles: useMiles,
                  ),
                ),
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
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpace.xxl)),
        ],
      ),
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.activity, required this.useMiles});

  final ActivityRow activity;
  final bool useMiles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(activityTrackProvider(activity.id));

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ActivityDetailScreen(activityId: activity.id),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.md,
              AppSpace.sm,
              AppSpace.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.name,
                        style: AppText.bodyStrong.copyWith(fontSize: 13.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${Fmt.shortDate(activity.startedAt)} · '
                        '${Fmt.timeOfDay(activity.startedAt)}',
                        style: AppText.caption.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                if (activity.newPrCount > 0)
                  Container(
                    margin: const EdgeInsets.only(right: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lime.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          size: 9,
                          color: AppColors.lime,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${activity.newPrCount} PR',
                          style: AppText.label.copyWith(
                            fontSize: 8,
                            color: AppColors.lime,
                          ),
                        ),
                      ],
                    ),
                  ),
                _MenuButton(activity: activity),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            child: track.when(
              data: (points) => RouteMap(
                points: points,
                height: 84,
                strokeWidth: 1.9,
                padding: 10,
                borderRadius: AppRadius.md,
                showEndMarker: false,
              ),
              loading: () => Container(
                height: 84,
                decoration: BoxDecoration(
                  color: const Color(0xFF101208),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              error: (_, _) => const SizedBox(height: 84),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Row(
              children: [
                Expanded(
                  child: MetricBlock(
                    label: 'Distance',
                    value: Fmt.distance(
                      activity.distanceMeters,
                      useMiles: useMiles,
                    ),
                    unit: Fmt.unitLabelLower(useMiles: useMiles),
                    valueSize: 24,
                  ),
                ),
                Expanded(
                  child: MetricBlock(
                    label: 'Time',
                    value: Fmt.duration(
                      Duration(milliseconds: activity.movingMs),
                    ),
                    valueSize: 24,
                  ),
                ),
                Expanded(
                  child: MetricBlock(
                    label: 'Pace',
                    value: Fmt.pace(
                      activity.avgPaceSecondsPerKm,
                      useMiles: useMiles,
                    ),
                    unit: '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                    valueSize: 24,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends ConsumerWidget {
  const _MenuButton({required this.activity});

  final ActivityRow activity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      icon: const Icon(
        Icons.more_horiz_rounded,
        size: 18,
        color: AppColors.textTertiary,
      ),
      color: AppColors.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      onSelected: (value) async {
        final repo = ref.read(activityRepositoryProvider);
        switch (value) {
          case 'rename':
            final name = await _promptRename(context, activity.name);
            if (name != null && name.trim().isNotEmpty) {
              await repo.rename(activity.id, name.trim());
            }
          case 'delete':
            final ok = await _confirmDelete(context);
            if (ok == true) await repo.delete(activity.id);
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'rename',
          child: Text('Rename', style: AppText.body),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Text(
            'Delete',
            style: TextStyle(color: AppColors.danger, fontSize: 14),
          ),
        ),
      ],
    );
  }

  Future<String?> _promptRename(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename activity'),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: AppText.bodyStrong,
          decoration: const InputDecoration(
            hintText: 'Activity name',
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.hairline),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.lime),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text(
              'Save',
              style: TextStyle(color: AppColors.lime),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete activity?'),
        content: const Text(
          'This permanently removes the run and its GPS data.',
          style: AppText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
