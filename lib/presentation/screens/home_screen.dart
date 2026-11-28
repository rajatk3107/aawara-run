import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../application/start_run.dart';
import '../app_shell.dart';
import '../app_tabs.dart';
import '../../domain/engines/pr_engine.dart';
import '../../domain/engines/progress_engine.dart';
import '../../domain/engines/splits_engine.dart';
import '../../domain/engines/track_builder.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/distances.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../widgets/plan_cards.dart';
import '../widgets/photo_strip.dart';
import '../widgets/common.dart';
import '../widgets/goal_sheet.dart';
import '../widgets/route_map.dart';
import 'activity_detail_screen.dart';
import 'manual_activity_screen.dart';
import 'settings_screen.dart';

/// Home dashboard: greeting, weekly volume, quick start, last session.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final useMiles = settings?.useMiles ?? false;
    final activities = ref.watch(activitiesProvider);
    final volume = ref.watch(weeklyVolumeProvider);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              0,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _Header(useMiles: useMiles),
                const _RecoveryBanner(),
                const SizedBox(height: AppSpace.xl),
                _WeeklyVolume(useMiles: useMiles, volume: volume),
                const SizedBox(height: AppSpace.lg),
                const PlanTodayCard(),
                const SizedBox(height: AppSpace.md),
                const _QuickStartCard(),
                const SizedBox(height: AppSpace.md),
                const _PresetRow(),
                _ProgressCards(useMiles: useMiles),
                const SizedBox(height: AppSpace.xl),
                SectionHeader(
                  title: 'Previous session',
                  trailing: 'History',
                  onTrailingTap: () {},
                ),
              ]),
            ),
          ),
          activities.when(
            data: (rows) {
              if (rows.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpace.lg),
                    child: _EmptyPrevious(),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                sliver: SliverList.separated(
                  itemCount: rows.length.clamp(0, 3),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpace.md),
                  itemBuilder: (context, i) => _PreviousSessionCard(
                    activity: rows[i],
                    useMiles: useMiles,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(AppSpace.xl),
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.lime,
                    ),
                  ),
                ),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Text(
                  'Could not load activities: $e',
                  style: AppText.caption,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpace.xxl)),
        ],
      ),
    );
  }
}

/// The current streak and the first goal, each opening the Progress tab.
class _ProgressCards extends ConsumerWidget {
  const _ProgressCards({required this.useMiles});

  final bool useMiles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facts = ref.watch(factsProvider).valueOrNull ?? const [];
    if (facts.isEmpty) return const SizedBox.shrink();
    final now = ref.watch(clockProvider)();
    final goals = ref.watch(goalsProvider).valueOrNull ?? const [];
    final streak = ProgressEngine.streakWeeks(facts, now: now);
    final thisWeekDone = facts.any(
      (f) =>
          !f.startedAt.isBefore(ProgressEngine.mondayOf(now)) &&
          !f.startedAt.isAfter(now),
    );
    void openProgress() =>
        ref.read(selectedTabProvider.notifier).state = AppTab.progress;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xl),
      child: Column(
        children: [
          AppCard(
            key: const Key('home-streak'),
            onTap: openProgress,
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.lime,
                  size: 22,
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$streak week streak', style: AppText.bodyStrong),
                      Text(
                        streak == 0
                            ? 'Get out this week to start one.'
                            : thisWeekDone
                            ? 'This week is done. Keep it going.'
                            : 'Get out this week to keep it alive.',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
          if (goals.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            GoalCard(
              key: const Key('home-goal'),
              goal: goals.first,
              progress: ProgressEngine.goalProgress(
                goals.first,
                facts,
                now: now,
              ),
              useMiles: useMiles,
              onTap: openProgress,
            ),
          ],
        ],
      ),
    );
  }
}

/// Prompts the user to save a session that was interrupted by a crash or an
/// OS kill. The snapshot is written every 10 s while recording.
class _RecoveryBanner extends ConsumerWidget {
  const _RecoveryBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recovered = ref.watch(recoverableSessionProvider).valueOrNull;
    if (recovered == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: AppCard(
        color: AppColors.limeWash,
        border: Border.all(color: AppColors.lime.withValues(alpha: 0.28)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.restore_rounded,
                  size: 15,
                  color: AppColors.lime,
                ),
                const SizedBox(width: AppSpace.sm),
                Text(
                  'UNFINISHED RUN',
                  style: AppText.label.copyWith(
                    fontSize: 9,
                    color: AppColors.lime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              '${Fmt.distance(recovered.distanceMeters)} km recorded on '
              '${Fmt.shortDate(recovered.startedAt)}',
              style: AppText.bodyStrong.copyWith(fontSize: 12.5),
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: GhostButton(
                    label: 'Discard',
                    height: 40,
                    onPressed: () async {
                      await ref
                          .read(activityRepositoryProvider)
                          .clearActiveSession();
                      ref.invalidate(recoverableSessionProvider);
                    },
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: LimeButton(
                    label: 'Save run',
                    height: 40,
                    onPressed: () async {
                      await _saveRecovered(context, ref, recovered);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveRecovered(
    BuildContext context,
    WidgetRef ref,
    RecoveredSession recovered,
  ) async {
    final repo = ref.read(activityRepositoryProvider);
    final prs = ref.read(prRepositoryProvider);

    final builder = TrackBuilder();
    builder.start(recovered.points.first.timestamp);
    for (final p in recovered.points) {
      builder.add(p);
    }

    const splitsEngine = SplitsEngine();
    final kmSplits = splitsEngine.compute(
      builder,
      unitMeters: 1000,
      unitLabel: 'km',
    );
    final mileSplits = splitsEngine.compute(
      builder,
      unitMeters: Distances.mile,
      unitLabel: 'mi',
    );

    final efforts = PrEngine().allEfforts(builder);
    final improved = await prs.applyEfforts(
      activityId: recovered.id,
      achievedAt: recovered.points.last.timestamp,
      efforts: efforts,
    );

    final summary = ActivitySummary(
      distanceMeters: builder.distanceMeters,
      elapsed: builder.points.last.elapsed,
      moving: builder.moving,
      elevationGain: builder.points.last.elevationGain,
      avgPaceSecondsPerKm: builder.averagePace,
      bestPaceSecondsPerKm: builder.bestPace(),
      avgSpeedKmh: builder.averageSpeedKmh,
      calories: Fmt.calories(builder.distanceMeters, builder.moving),
      loopCount: 0,
      milestoneCount: 0,
      newPrCount: improved.length,
      pointCount: builder.pointCount,
      avgAccuracy: builder.averageAccuracy,
    );

    await repo.saveCompleted(
      id: recovered.id,
      name: 'Recovered Run',
      startedAt: recovered.startedAt,
      endedAt: recovered.points.last.timestamp,
      summary: summary,
      track: builder.points,
      kmSplits: kmSplits,
      mileSplits: mileSplits,
      laps: const [],
      loops: const [],
      milestones: const [],
      status: 'recovered',
    );
    await repo.clearActiveSession();

    ref.invalidate(recoverableSessionProvider);
    ref.invalidate(activitiesProvider);

    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Recovered run saved')));
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.useMiles});

  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Fmt.weekdayLong(now),
                style: AppText.label.copyWith(
                  fontSize: 10,
                  letterSpacing: 1.8,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Ready to run?',
                style: AppText.title.copyWith(
                  fontSize: 26,
                  letterSpacing: -0.8,
                ),
              ),
            ],
          ),
        ),
        Tooltip(
          message: 'Add manual activity',
          child: GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ManualActivityScreen()),
            ),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.hairline),
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        GestureDetector(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.hairline),
            ),
            child: const Icon(
              Icons.tune_rounded,
              size: 17,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _WeeklyVolume extends StatelessWidget {
  const _WeeklyVolume({required this.useMiles, required this.volume});

  final bool useMiles;
  final AsyncValue<List<(DateTime, double)>> volume;

  @override
  Widget build(BuildContext context) {
    final days = volume.valueOrNull ?? const <(DateTime, double)>[];
    final total = days.fold<double>(0, (sum, d) => sum + d.$2);
    final goal = useMiles ? 45 * 1609.344 : 45 * 1000.0;
    final progress = (total / goal).clamp(0.0, 1.0);

    final values = days.map((d) => d.$2).toList();
    final todayIndex = days.isEmpty ? null : days.length - 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('WEEKLY VOLUME', style: AppText.sectionTitle),
            const Spacer(),
            Text(
              '${Fmt.distance(total, useMiles: useMiles, decimals: 1)} / '
              '${useMiles ? 28 : 45} ${Fmt.unitLabelLower(useMiles: useMiles)}',
              style: AppText.caption.copyWith(
                color: AppColors.lime,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        AppCard(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    '${Fmt.distance(total, useMiles: useMiles, decimals: 1)} '
                    '${Fmt.unitLabelLower(useMiles: useMiles)}',
                    style: AppText.metric(size: 22),
                  ),
                  const Spacer(),
                  Text(
                    '${(progress * 100).round()}%',
                    style: AppText.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.sm),
              ProgressBar(value: progress, height: 5),
              const SizedBox(height: AppSpace.md),
              SizedBox(
                height: 58,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.5),
                          child: _DayBar(
                            value: i < values.length ? values[i] : 0,
                            max: values.isEmpty
                                ? 1
                                : values.reduce((a, b) => a > b ? a : b),
                            isToday: i == todayIndex,
                            label: _dayLabel(i, days),
                          ),
                        ),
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

  String _dayLabel(int index, List<(DateTime, double)> days) {
    if (index >= days.length) return '';
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return names[days[index].$1.weekday - 1];
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.value,
    required this.max,
    required this.isToday,
    required this.label,
  });

  final double value;
  final double max;
  final bool isToday;
  final String label;

  @override
  Widget build(BuildContext context) {
    final fraction = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              widthFactor: 1.0,
              heightFactor: fraction == 0 ? 0.30 : (0.35 + fraction * 0.65),
              child: Container(
                decoration: BoxDecoration(
                  color: isToday
                      ? AppColors.lime
                      : (fraction > 0
                            ? AppColors.lime.withValues(alpha: 0.32)
                            : AppColors.chartTrack),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: AppText.caption.copyWith(
            fontSize: 8.5,
            color: isToday ? AppColors.lime : AppColors.textTertiary,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _QuickStartCard extends ConsumerWidget {
  const _QuickStartCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Stack(
        children: [
          Container(
            height: 108,
            decoration: const BoxDecoration(color: AppColors.lime),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: HatchPainter(
                color: Colors.black.withValues(alpha: 0.055),
                spacing: 8,
                strokeWidth: 1.6,
              ),
            ),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _start(context, ref),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.md,
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'QUICK START',
                            style: AppText.label.copyWith(
                              color: Colors.black.withValues(alpha: 0.55),
                              fontSize: 9,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'RUN',
                            style: AppText.displayItalic.copyWith(
                              fontSize: 40,
                              color: AppColors.onLime,
                              height: 0.95,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.22),
                            width: 1.4,
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.onLime,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Starts a run and jumps to the Run tab so the live dashboard is visible.
extension on _QuickStartCard {
  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(settingsProvider).valueOrNull;
    final autoLoop = settings?.autoLoopDetection ?? true;

    final outcome = await startRun(ref, autoLoopDetection: autoLoop);
    if (!context.mounted) return;

    // Only jump to the live dashboard once recording actually began;
    // otherwise the runner lands on an idle screen with no explanation.
    if (outcome == StartOutcome.started) {
      ref.read(selectedTabProvider.notifier).state = AppTab.record;
      return;
    }
    if (outcome == StartOutcome.alreadyRecording) {
      ref.read(selectedTabProvider.notifier).state = AppTab.record;
      return;
    }

    final message = outcome == StartOutcome.permissionDenied
        ? 'Location permission is required to record a run. '
              'Enable it in Settings > Apps > Aawara Run > Permissions.'
        : 'Location services are turned off. Turn on Location to record a run.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 6),
          backgroundColor: AppColors.danger,
        ),
      );
  }
}

class _PresetRow extends StatelessWidget {
  const _PresetRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: const [
          AppChip(
            label: 'Intervals',
            icon: Icons.timer_outlined,
            trailing: '8 x 400m',
          ),
          SizedBox(width: AppSpace.sm),
          AppChip(
            label: 'Distance',
            icon: Icons.straighten_rounded,
            trailing: '10k Tempo',
          ),
          SizedBox(width: AppSpace.sm),
          AppChip(
            label: 'Recovery',
            icon: Icons.favorite_border_rounded,
            trailing: '30 min',
          ),
        ],
      ),
    );
  }
}

class _PreviousSessionCard extends StatelessWidget {
  const _PreviousSessionCard({required this.activity, required this.useMiles});

  final ActivityRow activity;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final pace = activity.avgPaceSecondsPerKm;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ActivityDetailScreen(activityId: activity.id),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.md,
              AppSpace.lg,
              0,
            ),
            child: Row(
              children: [
                Text(
                  '${Fmt.shortDate(activity.startedAt)} · '
                  '${Fmt.timeOfDay(activity.startedAt)}',
                  style: AppText.caption.copyWith(fontSize: 10.5),
                ),
                const Spacer(),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            child: _MiniRoute(activityId: activity.id),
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
                    valueSize: 30,
                  ),
                ),
                Expanded(
                  child: MetricBlock(
                    label: 'Pace',
                    value: Fmt.pace(pace, useMiles: useMiles),
                    unit: Fmt.unitLabelLower(useMiles: useMiles),
                    valueSize: 30,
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

class _MiniRoute extends ConsumerWidget {
  const _MiniRoute({required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref
        .watch(activityPhotosProvider(activityId))
        .valueOrNull
        ?.firstOrNull;
    final route = _route(ref);
    if (photo == null) return route;
    return Row(
      children: [
        Expanded(child: route),
        const SizedBox(width: AppSpace.sm),
        SizedBox(
          key: const Key('feed-photo'),
          width: 96,
          height: 96,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: PhotoImage(photo.path, cacheWidth: 300),
          ),
        ),
      ],
    );
  }

  Widget _route(WidgetRef ref) {
    final points = ref.watch(activityTrackProvider(activityId));
    return points.when(
      data: (track) => RouteMap(
        points: track,
        height: 96,
        strokeWidth: 2.0,
        padding: 12,
        borderRadius: AppRadius.md,
        showEndMarker: false,
      ),
      loading: () => Container(
        height: 96,
        decoration: BoxDecoration(
          color: const Color(0xFF101208),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      error: (_, _) => const SizedBox(height: 96),
    );
  }
}

class _EmptyPrevious extends StatelessWidget {
  const _EmptyPrevious();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.xl,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.route_rounded,
            color: AppColors.textTertiary,
            size: 26,
          ),
          const SizedBox(height: AppSpace.md),
          Text('No runs yet', style: AppText.bodyStrong.copyWith(fontSize: 14)),
          const SizedBox(height: 4),
          Text('Your first run will appear here.', style: AppText.caption),
        ],
      ),
    );
  }
}
