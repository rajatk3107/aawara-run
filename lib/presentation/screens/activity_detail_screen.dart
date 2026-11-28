import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/maps/tile_sources.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/replay_timeline.dart';
import '../../domain/models/sport.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/gps_point.dart';
import '../widgets/heart_section.dart';
import '../widgets/segments_section.dart';
import '../widgets/pace_zones_section.dart';
import '../widgets/map_style_sheet.dart';
import '../widgets/photo_grid.dart';
import '../widgets/activity_charts.dart';
import '../widgets/common.dart';
import '../widgets/route_map_view.dart';
import '../widgets/route_name_dialog.dart';
import '../widgets/weather_row.dart';
import '../widgets/results_section.dart';
import '../widgets/same_route_section.dart';
import '../widgets/splits_table.dart';
import 'create_segment_screen.dart';
import 'crop_activity_screen.dart';
import 'merge_screen.dart';
import 'save_activity_screen.dart';
import 'share_activity_screen.dart';

/// Full activity detail, modelled on Strava's activity view:
/// full-bleed map with achievement badges, athlete header, PR banner,
/// stat grid, results, splits, pace chart and elevation chart.
class ActivityDetailScreen extends ConsumerWidget {
  const ActivityDetailScreen({super.key, required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = ref.watch(activityProvider(activityId));
    final settings = ref.watch(settingsProvider).valueOrNull;
    final useMiles = settings?.useMiles ?? false;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: activity.when(
        data: (row) {
          if (row == null) {
            return const EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Not found',
              message: 'This activity no longer exists.',
            );
          }
          return _DetailBody(activity: row, useMiles: useMiles);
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
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.activity, required this.useMiles});

  final dynamic activity;
  final bool useMiles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = activity.id as String;
    final track = ref.watch(activityTrackProvider(id));
    final kmSplits = ref.watch(activitySplitsProvider((id, 'km')));
    final mileSplits = ref.watch(activitySplitsProvider((id, 'mi')));
    final loops = ref.watch(activityLoopsProvider(id));
    final laps = ref.watch(activityLapsProvider(id));
    final efforts = ref.watch(activityBestEffortsProvider(id));
    final paceSeries = ref.watch(activityPaceSeriesProvider(id));
    final elevSeries = ref.watch(activityElevationSeriesProvider(id));
    final derived = ref.watch(activityDerivedStatsProvider(id)).valueOrNull;
    final sport = SportType.fromId(activity.sportType as String);
    final gap = sport.countsTowardRunRecords
        ? ref.watch(activityGapProvider(id)).valueOrNull
        : null;

    final distance = activity.distanceMeters as double;
    final moving = Duration(milliseconds: activity.movingMs as int);
    final elapsed = Duration(milliseconds: activity.elapsedMs as int);
    final avgPace = activity.avgPaceSecondsPerKm as double;
    final elevation = activity.elevationGain as double;
    final calories = activity.calories as int;
    // Activities saved before schema v2 have 0 in these columns; recompute
    // from the stored GPS points rather than showing a misleading zero.
    final storedMaxElev = activity.maxElevation as double;
    final maxElev = storedMaxElev > 0
        ? storedMaxElev
        : (derived?.maxElevation ?? 0);
    final storedMinElev = activity.minElevation as double;
    final minElev = storedMinElev > 0
        ? storedMinElev
        : (derived?.minElevation ?? 0);
    final storedSpeed = activity.maxSpeedKmh as double;
    final maxSpeed = storedSpeed > 0
        ? storedSpeed
        : (derived?.maxSpeedKmh ?? 0);
    final storedFastest = activity.fastestSplitSecondsPerKm as double;
    final fastestSplit = storedFastest > 0
        ? storedFastest
        : (derived?.fastestSplitSecondsPerKm ?? 0);
    final startedAt = activity.startedAt as DateTime;

    final avgElapsedPace = distance > 10 && elapsed.inSeconds > 0
        ? elapsed.inSeconds / (distance / 1000.0)
        : 0.0;

    final bestEfforts = efforts.valueOrNull ?? const <BestEffort>[];
    final prCount = bestEfforts.where((e) => e.isPersonalRecord).length;

    return CustomScrollView(
      slivers: [
        // Full-bleed map with floating controls and achievement badges.
        SliverToBoxAdapter(
          child: _MapHeader(
            activityId: id,
            sport: SportType.fromId(activity.sportType as String),
            track: track.valueOrNull ?? const [],
            bestEfforts: bestEfforts,
            onBack: () => Navigator.of(context).pop(),
            onExport: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ShareActivityScreen(activityId: id),
              ),
            ),
            onEdit: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SaveActivityScreen.edit(activityId: id),
              ),
            ),
            onCrop: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CropActivityScreen(activityId: id),
              ),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.xxl,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Athlete / date header.
              _AthleteHeader(startedAt: startedAt),

              const SizedBox(height: AppSpace.lg),

              Text(
                activity.name as String,
                style: AppText.title.copyWith(
                  fontSize: 26,
                  letterSpacing: -0.8,
                ),
              ),

              if ((activity.description as String?)?.trim().isNotEmpty ??
                  false) ...[
                const SizedBox(height: AppSpace.sm),
                _Description(
                  key: const Key('activity-description'),
                  text: (activity.description as String).trim(),
                ),
              ],
              if ((activity.privateNotes as String?)?.trim().isNotEmpty ??
                  false) ...[
                const SizedBox(height: AppSpace.sm),
                Row(
                  key: const Key('activity-notes'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: 14,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        (activity.privateNotes as String).trim(),
                        style: AppText.caption,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: AppSpace.lg),

              ActivityPhotoStrip(activityId: id),

              // PR banner.
              if (prCount > 0)
                _PrBanner(
                  count: prCount,
                  bestEffort: bestEfforts.firstWhere((e) => e.isPersonalRecord),
                  useMiles: useMiles,
                ),

              if (prCount > 0) const SizedBox(height: AppSpace.lg),

              // Primary stat grid — Strava's 2-column layout.
              _StatGrid(
                entries: [
                  (
                    'Distance',
                    Fmt.distance(distance, useMiles: useMiles),
                    Fmt.unitLabelLower(useMiles: useMiles),
                  ),
                  (
                    'Avg Pace',
                    Fmt.pace(avgPace, useMiles: useMiles),
                    '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                  ),
                  ('Moving Time', Fmt.duration(moving), null),
                  ('Elevation Gain', '${elevation.round()}', 'm'),
                  ('Calories', '$calories', 'Cal'),
                  ('Max Elevation', '${maxElev.round()}', 'm'),
                ],
              ),

              // Conditions at the start, right under the main numbers.
              WeatherRow(activityId: id),

              const SizedBox(height: AppSpace.xl),

              SegmentsSection(activityId: id),

              // Results — best efforts with ranks.
              if (bestEfforts.isNotEmpty) ...[
                ResultsSection(efforts: bestEfforts, useMiles: useMiles),
                const SizedBox(height: AppSpace.xl),
              ],

              // Same-route comparison (hidden until the route is repeated).
              SameRouteSection(activityId: activity.id),
              const SizedBox(height: AppSpace.md),

              // Splits with bar chart.
              SplitsTable(
                kmSplits: kmSplits.valueOrNull ?? const [],
                mileSplits: mileSplits.valueOrNull ?? const [],
                useMiles: useMiles,
              ),

              const SizedBox(height: AppSpace.xl),

              // Pace chart.
              _ChartSection(
                title: 'Pace',
                child: AreaChart(
                  points: paceSeries.valueOrNull ?? const [],
                  height: 190,
                  color: AppColors.lime,
                  averageValue: avgPace,
                  invertY: true,
                  // A steady run spans well under a second per km; without a
                  // floor every axis label rounds to the same value.
                  minRange: 30,
                  totalDistanceMeters: distance,
                  useMiles: useMiles,
                  unitLabel: Fmt.unitLabelLower(useMiles: useMiles),
                  yLabelBuilder: (v) => Fmt.pace(v, useMiles: useMiles),
                ),
              ),

              const SizedBox(height: AppSpace.lg),

              // Pace detail rows.
              _DetailRows(
                rows: [
                  (
                    'Avg Pace',
                    Fmt.pace(avgPace, useMiles: useMiles),
                    '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                  ),
                  if (gap != null && (gap - avgPace).abs() >= 3)
                    (
                      'Grade Adj. Pace',
                      Fmt.pace(gap, useMiles: useMiles),
                      '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                    ),
                  ('Moving Time', Fmt.duration(moving), null),
                  (
                    'Avg Elapsed Pace',
                    Fmt.pace(avgElapsedPace, useMiles: useMiles),
                    '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                  ),
                  ('Elapsed Time', Fmt.duration(elapsed), null),
                  (
                    'Fastest Split',
                    Fmt.pace(fastestSplit, useMiles: useMiles),
                    '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                  ),
                  ('Max Speed', maxSpeed.toStringAsFixed(1), 'km/h'),
                ],
              ),

              if (sport.countsTowardRunRecords)
                PaceZonesSection(activityId: id),

              HeartSection(
                activityId: id,
                distanceMeters: distance,
                useMiles: useMiles,
              ),

              const SizedBox(height: AppSpace.xl),

              // Elevation chart.
              _ChartSection(
                title: 'Elevation',
                child: AreaChart(
                  points: elevSeries.valueOrNull ?? const [],
                  height: 170,
                  color: AppColors.textSecondary,
                  totalDistanceMeters: distance,
                  useMiles: useMiles,
                  unitLabel: Fmt.unitLabelLower(useMiles: useMiles),
                  yLabelBuilder: (v) => v.toStringAsFixed(0),
                ),
              ),

              const SizedBox(height: AppSpace.lg),

              _DetailRows(
                rows: [
                  ('Elevation Gain', '${elevation.round()}', 'm'),
                  ('Max Elevation', '${maxElev.round()}', 'm'),
                  ('Min Elevation', '${minElev.round()}', 'm'),
                ],
              ),

              // Loops.
              loops.when(
                data: (list) => list.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: AppSpace.xl),
                        child: _LoopTable(loops: list, useMiles: useMiles),
                      ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),

              // Manual laps.
              laps.when(
                data: (list) => list.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: AppSpace.xl),
                        child: _LapTable(laps: list, useMiles: useMiles),
                      ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

/// Full-bleed map with floating back/export buttons and achievement badges.
class _MapHeader extends ConsumerStatefulWidget {
  const _MapHeader({
    required this.activityId,
    required this.sport,
    required this.track,
    required this.bestEfforts,
    required this.onBack,
    required this.onExport,
    required this.onEdit,
    required this.onCrop,
  });

  final String activityId;
  final List<TrackPoint> track;
  final List<BestEffort> bestEfforts;
  final VoidCallback onBack;
  final VoidCallback onExport;
  final VoidCallback onEdit;
  final VoidCallback onCrop;
  final SportType sport;

  @override
  ConsumerState<_MapHeader> createState() => _MapHeaderState();
}

class _MapHeaderState extends ConsumerState<_MapHeader>
    with SingleTickerProviderStateMixin {
  static const _replayLength = Duration(seconds: 12);
  late final AnimationController _replay = AnimationController(
    vsync: this,
    duration: _replayLength,
  );
  bool _replaying = false;
  int _speed = 1;
  ReplayTimeline? _timeline;
  List<TrackPoint>? _timelineFor;

  ReplayTimeline get timeline {
    if (!identical(_timelineFor, widget.track)) {
      _timelineFor = widget.track;
      _timeline = ReplayTimeline(widget.track);
    }
    return _timeline!;
  }

  /// Crop, and save as a route.
  Future<void> _more(BuildContext context, VoidCallback onCrop) async {
    final box = context.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    final at = box == null || overlay == null
        ? RelativeRect.fill
        : RelativeRect.fromRect(
            Rect.fromPoints(
              box.localToGlobal(
                box.size.topRight(Offset.zero),
                ancestor: overlay,
              ),
              box.localToGlobal(
                box.size.topRight(Offset.zero),
                ancestor: overlay,
              ),
            ),
            Offset.zero & overlay.size,
          );
    final choice = await showMenu<String>(
      context: context,
      position: at,
      color: AppColors.surfaceRaised,
      items: [
        if (widget.track.length >= 2) ...const [
          PopupMenuItem(
            key: Key('route-save'),
            value: 'route',
            child: ListTile(
              leading: Icon(Icons.route_rounded),
              title: Text('Save as route'),
            ),
          ),
          PopupMenuItem(
            key: Key('activity-crop'),
            value: 'crop',
            child: ListTile(
              leading: Icon(Icons.content_cut_rounded),
              title: Text('Crop activity'),
            ),
          ),
        ],
        const PopupMenuItem(
          key: Key('activity-merge'),
          value: 'merge',
          child: ListTile(
            leading: Icon(Icons.merge_rounded),
            title: Text('Merge with…'),
          ),
        ),
      ],
    );
    if (!mounted) return;
    switch (choice) {
      case 'crop':
        onCrop();
      case 'route':
        await _saveAsRoute();
      case 'merge':
        await _merge();
    }
  }

  Future<void> _merge() async {
    final messenger = ScaffoldMessenger.of(context);
    final id = widget.activityId;
    final merged = await Navigator.of(
      context,
    ).push<int>(MaterialPageRoute(builder: (_) => MergeScreen(activityId: id)));
    if (merged == null || !mounted) return;
    ref.invalidate(activityProvider(id));
    ref.invalidate(activityTrackProvider(id));
    ref.invalidate(activityHeartProvider(id));
    ref.invalidate(activitySegmentsProvider(id));
    ref.invalidate(activityWeatherProvider(id));
    messenger.showSnackBar(
      SnackBar(content: Text('Merged $merged activities')),
    );
  }

  Future<void> _saveAsRoute() async {
    final messenger = ScaffoldMessenger.of(context);
    final name = await askRouteName(context);
    if (name == null) return;
    try {
      await ref
          .read(routeRepositoryProvider)
          .fromActivity(widget.activityId, name);
      ref.invalidate(routesProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Saved to your routes')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text("Couldn't save: $e")));
    }
  }

  @override
  void dispose() {
    _replay.dispose();
    super.dispose();
  }

  void _play() {
    setState(() => _replaying = true);
    if (_replay.value >= 1) _replay.value = 0;
    _replay.forward();
  }

  void _toggle() {
    if (_replay.isAnimating) {
      _replay.stop();
      setState(() {});
    } else {
      _play();
    }
  }

  void _toggleSpeed() {
    setState(() => _speed = _speed == 1 ? 2 : 1);
    _replay.duration = _replayLength ~/ _speed;
    if (_replay.isAnimating) _replay.forward();
  }

  void _close() {
    _replay.stop();
    _replay.value = 0;
    setState(() => _replaying = false);
  }

  @override
  Widget build(BuildContext context) {
    final track = widget.track;
    final bestEfforts = widget.bestEfforts;
    final onBack = widget.onBack;
    final onCrop = widget.onCrop;
    final onEdit = widget.onEdit;
    final onExport = widget.onExport;
    final cache = ref.watch(tileCacheProvider).valueOrNull;
    final (source, offline) = ref.watch(mapAppearanceProvider);
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;

    return SizedBox(
      height: 380,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _replay,
              builder: (_, _) => RouteMapView(
                points: track,
                height: 380,
                borderRadius: 0,
                padding: const EdgeInsets.all(40),
                tileCache: cache,
                source: source,
                offline: offline,
                replayProgress: _replaying ? _replay.value : null,
              ),
            ),
          ),

          // Top controls.
          Positioned(
            top: MediaQuery.of(context).padding.top + AppSpace.sm,
            left: AppSpace.lg,
            right: AppSpace.lg,
            child: Row(
              children: [
                _CircleButton(icon: Icons.arrow_back_rounded, onTap: onBack),
                const Spacer(),
                if (!offline) ...[
                  _CircleButton(
                    key: const Key('map-layers'),
                    icon: Icons.layers_outlined,
                    tooltip: 'Map style',
                    onTap: () async {
                      final style = await showMapStyleSheet(
                        context,
                        ref.read(settingsProvider).valueOrNull?.mapStyle ??
                            MapStyle.dark,
                      );
                      if (style != null) {
                        await ref
                            .read(settingsProvider.notifier)
                            .setMapStyle(style);
                      }
                    },
                  ),
                  const SizedBox(width: AppSpace.sm),
                ],
                if (track.length >= 2 &&
                    widget.sport.countsTowardRunRecords) ...[
                  _CircleButton(
                    key: const Key('segment-create'),
                    icon: Icons.timeline_rounded,
                    tooltip: 'New segment',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CreateSegmentScreen(activityId: widget.activityId),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                ],
                _CircleButton(
                  key: const Key('activity-more'),
                  icon: Icons.more_horiz_rounded,
                  tooltip: 'More',
                  onTap: () => _more(context, onCrop),
                ),
                const SizedBox(width: AppSpace.sm),
                _CircleButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit activity',
                  onTap: onEdit,
                ),
                const SizedBox(width: AppSpace.sm),
                _CircleButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: 'Share',
                  onTap: onExport,
                ),
              ],
            ),
          ),

          if (!_replaying && track.length >= 2)
            Positioned(
              right: AppSpace.lg,
              bottom: AppSpace.lg + 8,
              child: _CircleButton(
                key: const Key('replay-play'),
                icon: Icons.play_arrow_rounded,
                tooltip: 'Replay',
                onTap: _play,
              ),
            ),

          if (_replaying)
            Positioned(
              left: AppSpace.md,
              right: AppSpace.md,
              bottom: AppSpace.md + 8,
              child: AnimatedBuilder(
                animation: _replay,
                builder: (_, _) => _ReplayPanel(
                  frame: timeline.at(_replay.value),
                  progress: _replay.value,
                  playing: _replay.isAnimating,
                  speed: _speed,
                  useMiles: useMiles,
                  showsSpeed: widget.sport.showsSpeed,
                  onToggle: _toggle,
                  onScrub: (v) {
                    _replay.stop();
                    _replay.value = v;
                  },
                  onSpeed: _toggleSpeed,
                  onClose: _close,
                ),
              ),
            ),

          // Achievement badges, anchored to the route.
          if (bestEfforts.isNotEmpty && !_replaying)
            Positioned(
              left: AppSpace.lg,
              right: 72,
              bottom: AppSpace.lg,
              child: Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  for (final e in bestEfforts.take(2))
                    _AchievementBadge(effort: e),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
    final t = tooltip;
    return t == null ? button : Tooltip(message: t, child: button);
  }
}

/// Strava-style achievement pill: trophy + label + rank.
class _AchievementBadge extends StatelessWidget {
  const _AchievementBadge({required this.effort});

  final BestEffort effort;

  @override
  Widget build(BuildContext context) {
    final isPr = effort.isPersonalRecord;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: isPr
              ? AppColors.lime.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPr ? Icons.emoji_events_rounded : Icons.military_tech_rounded,
            size: 13,
            color: isPr ? AppColors.lime : AppColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Text(
            isPr
                ? 'Fastest ${effort.label}'
                : '${effort.rank}${_ordinal(effort.rank)} fastest ${effort.label}',
            style: AppText.caption.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  String _ordinal(int? n) => switch (n) {
    1 => 'st',
    2 => 'nd',
    3 => 'rd',
    _ => 'th',
  };
}

class _AthleteHeader extends StatelessWidget {
  const _AthleteHeader({required this.startedAt});

  final DateTime startedAt;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.hairline),
          ),
          child: const Icon(
            Icons.person_rounded,
            size: 20,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('You', style: AppText.bodyStrong.copyWith(fontSize: 13)),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(
                    Icons.directions_run_rounded,
                    size: 11,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${Fmt.shortDate(startedAt)} at '
                    '${Fmt.timeOfDay(startedAt)}',
                    style: AppText.caption.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The gold PR banner Strava shows when an activity sets a record.
class _PrBanner extends StatelessWidget {
  const _PrBanner({
    required this.count,
    required this.bestEffort,
    required this.useMiles,
  });

  final int count;
  final BestEffort bestEffort;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final improvement = bestEffort.improvementSeconds;

    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.lime,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              size: 22,
              color: AppColors.onLime,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count == 1
                      ? 'Your fastest ${bestEffort.label} ever!'
                      : '$count personal records!',
                  style: AppText.bodyStrong.copyWith(fontSize: 13.5),
                ),
                if (improvement != null && improvement > 0) ...[
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lime.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 14,
                          color: AppColors.lime,
                        ),
                        Text(
                          Fmt.duration(Duration(seconds: improvement)),
                          style: AppText.label.copyWith(
                            fontSize: 10,
                            color: AppColors.lime,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-column stat grid, Strava's primary summary layout.
class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.entries});

  /// (label, value, unit)
  final List<(String, String, String?)> entries;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < entries.length; i += 2) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _cell(entries[i])),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                child: i + 1 < entries.length
                    ? _cell(entries[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _cell((String, String, String?) entry) {
    final (label, value, unit) = entry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption.copyWith(fontSize: 11)),
        const SizedBox(height: 3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.metric(size: 24),
              ),
            ),
            if (unit != null) ...[
              const SizedBox(width: 3),
              Text(unit, style: AppText.label.copyWith(fontSize: 9)),
            ],
          ],
        ),
      ],
    );
  }
}

/// A titled chart block with an info affordance.
class _ChartSection extends StatelessWidget {
  const _ChartSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: AppText.title.copyWith(fontSize: 20)),
            const Spacer(),
            const Icon(
              Icons.info_outline_rounded,
              size: 16,
              color: AppColors.textTertiary,
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        child,
      ],
    );
  }
}

/// Label / value rows, Strava's secondary detail list.
class _DetailRows extends StatelessWidget {
  const _DetailRows({required this.rows});

  /// (label, value, unit)
  final List<(String, String, String?)> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (label, value, unit) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                Text(label, style: AppText.body.copyWith(fontSize: 13)),
                const Spacer(),
                Text(value, style: AppText.bodyStrong.copyWith(fontSize: 13)),
                if (unit != null) ...[
                  const SizedBox(width: 3),
                  Text(unit, style: AppText.label.copyWith(fontSize: 9)),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _LoopTable extends StatelessWidget {
  const _LoopTable({required this.loops, required this.useMiles});

  final List<Loop> loops;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Loops (${loops.length})'),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
          child: Column(
            children: [
              for (final l in loops)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          '${l.index}',
                          style: AppText.metric(
                            size: 14,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 62,
                        child: Text(
                          '${Fmt.distance(l.distanceMeters, useMiles: useMiles)} '
                          '${Fmt.unitLabelLower(useMiles: useMiles)}',
                          style: AppText.bodyStrong.copyWith(fontSize: 12),
                        ),
                      ),
                      Text(
                        Fmt.duration(l.duration),
                        style: AppText.body.copyWith(fontSize: 12),
                      ),
                      const Spacer(),
                      Text(
                        Fmt.pace(l.paceSecondsPerKm, useMiles: useMiles),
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

/// How a workout lap went against its pace target; null without one.
String? lapVerdict(Lap l) {
  final fast = l.targetFast, slow = l.targetSlow;
  final pace = l.paceSecondsPerKm;
  if (fast == null || slow == null || pace <= 0) return null;
  if (pace < fast) return 'Fast';
  if (pace > slow) return 'Slow';
  return 'On target';
}

class _LapTable extends StatelessWidget {
  const _LapTable({required this.laps, required this.useMiles});

  final List<Lap> laps;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final workout = laps.any((l) => l.label != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: workout
              ? 'Workout (${laps.length} steps)'
              : 'Manual laps (${laps.length})',
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
          child: Column(
            children: [
              for (final l in laps)
                Padding(
                  key: Key('lap-${l.index}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (l.label != null)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.label!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.bodyStrong.copyWith(
                                  fontSize: 12.5,
                                  color: l.kind == 'work'
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            if (lapVerdict(l) case final verdict?)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: switch (verdict) {
                                    'On target' => AppColors.lime,
                                    'Fast' => AppColors.warning,
                                    _ => AppColors.surfaceHigh,
                                  },
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                ),
                                child: Text(
                                  verdict,
                                  style: AppText.caption.copyWith(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: verdict == 'Slow'
                                        ? AppColors.textPrimary
                                        : AppColors.onLime,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      Row(
                        children: [
                          SizedBox(
                            width: 24,
                            child: Text(
                              '${l.index}',
                              style: AppText.metric(
                                size: 14,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 62,
                            child: Text(
                              '${Fmt.distance(l.distanceMeters, useMiles: useMiles)} '
                              '${Fmt.unitLabelLower(useMiles: useMiles)}',
                              style: AppText.bodyStrong.copyWith(fontSize: 12),
                            ),
                          ),
                          Text(
                            Fmt.duration(l.duration),
                            style: AppText.body.copyWith(fontSize: 12),
                          ),
                          const Spacer(),
                          Text(
                            Fmt.pace(l.paceSecondsPerKm, useMiles: useMiles),
                            style: AppText.metric(size: 16),
                          ),
                        ],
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

/// Distance, time and pace at the replay's moment, with its controls.
class _ReplayPanel extends StatelessWidget {
  const _ReplayPanel({
    required this.frame,
    required this.progress,
    required this.playing,
    required this.speed,
    required this.useMiles,
    required this.showsSpeed,
    required this.onToggle,
    required this.onScrub,
    required this.onSpeed,
    required this.onClose,
  });

  final ReplayFrame frame;
  final double progress;
  final bool playing;
  final int speed;
  final bool useMiles;
  final bool showsSpeed;
  final VoidCallback onToggle;
  final ValueChanged<double> onScrub;
  final VoidCallback onSpeed;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final seconds = frame.moving.inMilliseconds / 1000;
    final kmh = seconds > 0 ? frame.meters / seconds * 3.6 : 0.0;
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    Widget metric(String label, String value, String? suffix) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppText.label.copyWith(fontSize: 9)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: AppText.title.copyWith(
                    fontSize: 22,
                    letterSpacing: -0.4,
                  ),
                ),
                if (suffix != null) ...[
                  const SizedBox(width: 3),
                  Text(suffix, style: AppText.caption),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return Container(
      key: const Key('replay-hud'),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.sm,
        AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.bg.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              metric(
                'Distance',
                Fmt.distance(frame.meters, useMiles: useMiles),
                unit,
              ),
              metric('Time', Fmt.duration(frame.moving), null),
              showsSpeed
                  ? metric(
                      'Avg speed',
                      (useMiles ? kmh / 1.609344 : kmh).toStringAsFixed(1),
                      useMiles ? 'mph' : 'km/h',
                    )
                  : metric(
                      'Avg pace',
                      Fmt.pace(frame.paceSecondsPerKm, useMiles: useMiles),
                      '/$unit',
                    ),
            ],
          ),
          Row(
            children: [
              IconButton(
                key: const Key('replay-toggle'),
                tooltip: playing ? 'Pause' : 'Play',
                icon: Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: AppColors.lime,
                ),
                onPressed: onToggle,
              ),
              Expanded(
                child: Slider(
                  key: const Key('replay-scrub'),
                  value: progress.clamp(0.0, 1.0),
                  activeColor: AppColors.lime,
                  inactiveColor: AppColors.surfaceHigh,
                  onChanged: onScrub,
                ),
              ),
              TextButton(
                key: const Key('replay-speed'),
                onPressed: onSpeed,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  minimumSize: const Size(40, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: Text('$speed×'),
              ),
              IconButton(
                key: const Key('replay-close'),
                tooltip: 'Stop replay',
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                ),
                onPressed: onClose,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The activity's description; long ones fold to a few lines.
class _Description extends StatefulWidget {
  const _Description({super.key, required this.text});

  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  static const _folded = 6;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final style = AppText.body.copyWith(color: AppColors.textSecondary);
    final long =
        '\n'.allMatches(widget.text).length >= _folded ||
        widget.text.length > 360;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (long && !_open)
          Text(
            widget.text,
            style: style,
            maxLines: _folded,
            overflow: TextOverflow.ellipsis,
          )
        else
          SelectableText(widget.text, style: style),
        if (long && !_open)
          GestureDetector(
            key: const Key('activity-description-more'),
            onTap: () => setState(() => _open = true),
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Show more',
                style: AppText.bodyStrong.copyWith(color: AppColors.lime),
              ),
            ),
          ),
      ],
    );
  }
}
