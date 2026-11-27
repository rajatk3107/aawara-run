import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../data/maps/tile_cache.dart';
import '../../core/theme/app_theme.dart';
import '../../data/maps/tile_sources.dart';
import '../../domain/engines/trophy_engine.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/gps_point.dart';
import '../widgets/common.dart';
import '../widgets/activity_charts.dart';
import '../widgets/results_section.dart';
import '../widgets/route_map_view.dart';
import '../widgets/splits_table.dart';
import 'share_activity_screen.dart';

/// Post-run report: summary, PRs, splits, loops, route and charts.
class RunSummaryScreen extends ConsumerWidget {
  const RunSummaryScreen({super.key, required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = ref.watch(activityProvider(activityId));
    final settings = ref.watch(settingsProvider).valueOrNull;
    final useMiles = settings?.useMiles ?? false;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Run Summary'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded, size: 18),
            onPressed: () => _share(context, ref),
          ),
          const SizedBox(width: AppSpace.sm),
        ],
      ),
      body: activity.when(
        data: (row) {
          if (row == null) {
            return const EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Activity not found',
              message: 'This run may have been deleted.',
            );
          }
          return _SummaryBody(activity: row, useMiles: useMiles);
        },
        loading: () => const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.lime,
            ),
          ),
        ),
        error: (e, _) => Center(child: Text('$e', style: AppText.caption)),
      ),
    );
  }

  void _share(BuildContext context, WidgetRef ref) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShareActivityScreen(activityId: activityId),
      ),
    );
  }
}

class _SummaryBody extends ConsumerWidget {
  const _SummaryBody({required this.activity, required this.useMiles});

  final dynamic activity;
  final bool useMiles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(activityTrackProvider(activity.id));
    final kmSplits = ref.watch(activitySplitsProvider((activity.id, 'km')));
    final mileSplits = ref.watch(activitySplitsProvider((activity.id, 'mi')));
    final loops = ref.watch(activityLoopsProvider(activity.id));
    final milestones = ref.watch(activityMilestonesProvider(activity.id));
    final efforts = ref.watch(activityBestEffortsProvider(activity.id));
    final paceSeries = ref.watch(activityPaceSeriesProvider(activity.id));

    final distance = activity.distanceMeters as double;
    final moving = Duration(milliseconds: activity.movingMs as int);
    final elapsed = Duration(milliseconds: activity.elapsedMs as int);
    final avgPace = activity.avgPaceSecondsPerKm as double;
    final calories = activity.calories as int;
    final elevation = activity.elevationGain as double;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.lg,
        AppSpace.xxl,
      ),
      children: [
        // Hero route card with the activity title overlaid.
        _HeroRouteCard(
          activityId: activity.id,
          title: activity.name as String,
          subtitle:
              '${Fmt.shortDate(activity.startedAt as DateTime)} · '
              '${Fmt.timeOfDay(activity.startedAt as DateTime)}',
          track: track.valueOrNull ?? const [],
          hasPr: (activity.newPrCount as int) > 0,
          tileCache: ref.watch(tileCacheProvider).valueOrNull,
          source: ref.watch(mapAppearanceProvider).$1,
          offline: ref.watch(mapAppearanceProvider).$2,
        ),
        const SizedBox(height: AppSpace.md),
        _NewTrophies(activityId: activity.id as String),

        // Primary stat grid.
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'Distance',
                value: Fmt.distance(distance, useMiles: useMiles),
                unit: Fmt.unitLabel(useMiles: useMiles),
                icon: Icons.straighten_rounded,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: StatTile(
                label: 'Time',
                value: Fmt.duration(moving),
                icon: Icons.timer_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'Avg pace',
                value: Fmt.pace(avgPace, useMiles: useMiles),
                unit: '/${Fmt.unitLabel(useMiles: useMiles)}',
                icon: Icons.bolt_rounded,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: StatTile(
                label: 'Calories',
                value: '$calories',
                unit: 'KCAL',
                icon: Icons.local_fire_department_rounded,
                accent: AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'Elev gain',
                value: '${elevation.round()}',
                unit: 'M',
                icon: Icons.terrain_rounded,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: StatTile(
                label: 'Elapsed',
                value: Fmt.duration(elapsed),
                icon: Icons.schedule_rounded,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpace.xl),

        // Pace analysis chart.
        paceSeries.when(
          data: (series) => _PaceAnalysis(
            series: series,
            averagePace: avgPace,
            distanceMeters: distance,
            useMiles: useMiles,
          ),
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),

        const SizedBox(height: AppSpace.xl),

        // Results — best efforts with all-time ranks.
        efforts.when(
          data: (list) => list.isEmpty
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ResultsSection(efforts: list, useMiles: useMiles),
                    const SizedBox(height: AppSpace.xl),
                  ],
                ),
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),

        // Personal records achieved.
        milestones.when(
          data: (list) {
            final prs = list.where((m) => m.isPersonalRecord).toList();
            if (prs.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Records achieved'),
                for (final pr in prs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm),
                    child: _PrRow(milestone: pr, useMiles: useMiles),
                  ),
                const SizedBox(height: AppSpace.lg),
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),

        // Splits with km/mile tabs.
        SplitsTable(
          kmSplits: kmSplits.valueOrNull ?? const [],
          mileSplits: mileSplits.valueOrNull ?? const [],
          useMiles: useMiles,
        ),

        const SizedBox(height: AppSpace.xl),

        // Loops.
        loops.when(
          data: (list) => list.isEmpty
              ? const SizedBox.shrink()
              : _LoopsSection(loops: list, useMiles: useMiles),
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),

        const SizedBox(height: AppSpace.xl),

        // Route.
        const SectionHeader(title: 'Route'),
        RouteMapView(
          points: track.valueOrNull ?? const [],
          height: 220,
          tileCache: ref.watch(tileCacheProvider).valueOrNull,
          source: ref.watch(mapAppearanceProvider).$1,
          offline: ref.watch(mapAppearanceProvider).$2,
        ),
        const SizedBox(height: AppSpace.xl),

        LimeButton(label: 'DONE', onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

class _HeroRouteCard extends StatelessWidget {
  const _HeroRouteCard({
    required this.activityId,
    required this.title,
    required this.subtitle,
    required this.track,
    required this.hasPr,
    required this.tileCache,
    required this.source,
    required this.offline,
  });

  final String activityId;
  final String title;
  final String subtitle;
  final List<TrackPoint> track;
  final bool hasPr;
  final TileCache? tileCache;
  final TileSource source;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        height: 210,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RouteMapView(
              points: track,
              height: 210,
              borderRadius: 0,
              interactive: false,
              padding: const EdgeInsets.all(34),
              tileCache: tileCache,
              source: source,
              offline: offline,
            ),
            Positioned(
              left: AppSpace.lg,
              right: AppSpace.lg,
              bottom: AppSpace.lg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasPr)
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpace.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lime,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 10,
                            color: AppColors.onLime,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'NEW PERSONAL BEST',
                            style: AppText.label.copyWith(
                              fontSize: 8,
                              color: AppColors.onLime,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Text(
                    title.toUpperCase(),
                    style: AppText.displayItalic.copyWith(
                      fontSize: 30,
                      height: 0.95,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.6),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppText.caption.copyWith(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pace over distance, using the same chart as the activity detail screen.
///
/// A per-split bar chart degenerates into a solid block when every split has
/// the same pace, which is exactly what a steady run produces.
class _PaceAnalysis extends StatelessWidget {
  const _PaceAnalysis({
    required this.series,
    required this.averagePace,
    required this.distanceMeters,
    required this.useMiles,
  });

  final List<(double, double)> series;
  final double averagePace;
  final double distanceMeters;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    if (series.length < 2) return const SizedBox.shrink();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('PACE ANALYSIS', style: AppText.sectionTitle),
              const Spacer(),
              const StatusDot(color: AppColors.lime, label: 'Pace'),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          AreaChart(
            points: series,
            height: 150,
            averageValue: averagePace,
            invertY: true,
            minRange: 30,
            totalDistanceMeters: distanceMeters,
            useMiles: useMiles,
            unitLabel: Fmt.unitLabelLower(useMiles: useMiles),
            yLabelBuilder: (v) => Fmt.pace(v, useMiles: useMiles),
          ),
        ],
      ),
    );
  }
}

class _PrRow extends StatelessWidget {
  const _PrRow({required this.milestone, required this.useMiles});

  final Milestone milestone;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final delta = milestone.deltaSeconds;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.limeWash,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              size: 16,
              color: AppColors.lime,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                milestone.label,
                style: AppText.bodyStrong.copyWith(fontSize: 13),
              ),
              Text(
                delta == null
                    ? 'First record'
                    : '${Fmt.signedSeconds(delta)} vs previous',
                style: AppText.caption.copyWith(fontSize: 10.5),
              ),
            ],
          ),
          const Spacer(),
          Text(
            Fmt.duration(milestone.moving),
            style: AppText.metric(size: 22, color: AppColors.lime),
          ),
        ],
      ),
    );
  }
}

class _LoopsSection extends StatelessWidget {
  const _LoopsSection({required this.loops, required this.useMiles});

  final List<Loop> loops;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final paces = loops.map((l) => l.paceSecondsPerKm).toList();
    final fastest = paces.reduce((a, b) => a < b ? a : b);
    final slowest = paces.reduce((a, b) => a > b ? a : b);
    final avg = paces.reduce((a, b) => a + b) / paces.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Loops (${loops.length})'),
        AppCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: MetricBlock(
                      label: 'Fastest',
                      value: Fmt.pace(fastest, useMiles: useMiles),
                      unit: '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                      valueSize: 24,
                      valueColor: AppColors.lime,
                    ),
                  ),
                  Expanded(
                    child: MetricBlock(
                      label: 'Average',
                      value: Fmt.pace(avg, useMiles: useMiles),
                      unit: '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                      valueSize: 24,
                    ),
                  ),
                  Expanded(
                    child: MetricBlock(
                      label: 'Slowest',
                      value: Fmt.pace(slowest, useMiles: useMiles),
                      unit: '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                      valueSize: 24,
                      valueColor: AppColors.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.lg),
              for (final loop in loops)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Center(
                          child: Text(
                            '${loop.index}',
                            style: AppText.label.copyWith(
                              fontSize: 9,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Text(
                        '${Fmt.distance(loop.distanceMeters, useMiles: useMiles)} '
                        '${Fmt.unitLabelLower(useMiles: useMiles)}',
                        style: AppText.body.copyWith(fontSize: 12.5),
                      ),
                      const Spacer(),
                      Text(
                        Fmt.duration(loop.duration),
                        style: AppText.bodyStrong.copyWith(fontSize: 12.5),
                      ),
                      const SizedBox(width: AppSpace.lg),
                      Text(
                        Fmt.pace(loop.paceSecondsPerKm, useMiles: useMiles),
                        style: AppText.metric(size: 16),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Trophies and monthly badges this activity earned; nothing when none.
class _NewTrophies extends ConsumerWidget {
  const _NewTrophies({required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trophies = ref.watch(trophyCaseProvider).valueOrNull;
    if (trophies == null) return const SizedBox.shrink();
    final titles = TrophyEngine.earnedBy(trophies, activityId);
    if (titles.isEmpty) return const SizedBox.shrink();
    return Padding(
      key: const Key('new-trophies'),
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.lime,
                  size: 20,
                ),
                const SizedBox(width: AppSpace.sm),
                Text('New trophies', style: AppText.bodyStrong),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final t in titles) AppChip(label: t, selected: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
