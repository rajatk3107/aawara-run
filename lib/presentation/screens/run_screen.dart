import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../application/run_controller.dart';
import '../../application/start_run.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/cue_steps.dart';
import '../../domain/models/distances.dart';
import '../../domain/models/sport.dart';
import '../../data/maps/tile_sources.dart';
import '../../domain/models/workout.dart';
import '../widgets/workout_picker.dart';
import '../widgets/common.dart';
import '../widgets/route_map.dart';
import '../widgets/route_map_view.dart';
import '../widgets/sport_picker_sheet.dart';
import 'save_activity_screen.dart';
import '../widgets/route_picker.dart';
import '../../domain/models/saved_route.dart';

/// The live running dashboard.
///
/// Layout follows the reference: duration, distance and pace stacked as the
/// three hero metrics, with a large pause control anchored at the bottom.
class RunScreen extends ConsumerStatefulWidget {
  const RunScreen({super.key});

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen> {
  StreamSubscription<RunEvent>? _eventSub;
  final List<_Banner> _banners = [];
  bool _showMap = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = ref.read(runControllerProvider);
      _eventSub = controller.events.listen(_onEvent);
    });
  }

  void _onEvent(RunEvent event) {
    if (!mounted) return;
    final banner = switch (event) {
      MilestoneReached(:final milestone) => _Banner(
        title: milestone.isPersonalRecord
            ? '${milestone.label} — NEW PR'
            : '${milestone.label} reached',
        subtitle: milestone.isPersonalRecord
            ? '${Fmt.duration(milestone.moving)} · '
                  '${Fmt.signedSeconds(milestone.deltaSeconds ?? 0)} vs best'
            : '${Fmt.duration(milestone.moving)} · '
                  '${Fmt.pace(milestone.paceSecondsPerKm)}/km',
        accent: milestone.isPersonalRecord,
      ),
      LoopCompleted(:final loop) => _Banner(
        title: 'Loop ${loop.index} complete',
        subtitle:
            '${Fmt.distance(loop.distanceMeters)} km · '
            '${Fmt.duration(loop.duration)}',
        accent: false,
      ),
      LapCompleted(:final lap) => _Banner(
        title: 'Lap ${lap.index}',
        subtitle:
            '${Fmt.distance(lap.distanceMeters)} km · '
            '${Fmt.duration(lap.duration)}',
        accent: false,
      ),
      NewPersonalRecord(:final record) => _Banner(
        title: '${record.label} personal record',
        subtitle: record.improvementSeconds != null
            ? '${Fmt.signedSeconds(-record.improvementSeconds!)} faster'
            : 'First record',
        accent: true,
      ),
    };

    setState(() => _banners.insert(0, banner));
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      setState(() {
        if (_banners.isNotEmpty) _banners.removeLast();
      });
    });
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(runControllerProvider);
    final stats = controller.stats;
    final settings = ref.watch(settingsProvider).valueOrNull;
    final useMiles = settings?.useMiles ?? false;

    if (!stats.isRecording) {
      return _IdleRunView(useMiles: useMiles);
    }

    return _ActiveRunView(
      controller: controller,
      stats: stats,
      useMiles: useMiles,
      banners: _banners,
      autoLoop: controller.autoLoopForRun,
      showMap: _showMap,
      onToggleMap: (v) => setState(() => _showMap = v),
    );
  }
}

class _Banner {
  const _Banner({
    required this.title,
    required this.subtitle,
    required this.accent,
  });
  final String title;
  final String subtitle;
  final bool accent;
}

/// Pre-run state: loop mode choice plus a single large start control.
class _IdleRunView extends ConsumerStatefulWidget {
  const _IdleRunView({required this.useMiles});

  final bool useMiles;

  @override
  ConsumerState<_IdleRunView> createState() => _IdleRunViewState();
}

class _IdleRunViewState extends ConsumerState<_IdleRunView> {
  /// Null until the user touches the selector, so the persisted preference is
  /// used as the initial value without fighting the user's choice.
  bool? _autoLoopOverride;

  bool _autoLoop(bool fallback) => _autoLoopOverride ?? fallback;

  SportType _sport = SportType.run;

  /// The workout to run; null for a free run.
  Workout? _workout;

  /// Once the runner has chosen, today's planned workout no longer applies.
  bool _picked = false;

  /// The route to follow; a route sent from its page applies until the
  /// runner picks.
  SavedRoute? _route;
  bool _routePicked = false;

  SavedRoute? _effectiveRoute(WidgetRef ref) =>
      _routePicked ? _route : ref.watch(pendingRouteProvider) ?? _route;

  /// Today's planned workout, unless the runner picked something else.
  Workout? _effectiveWorkout(WidgetRef ref) {
    if (_picked) return _workout;
    final now = ref.read(clockProvider)();
    final id = ref.watch(planProvider).valueOrNull?.on(now)?.session.workoutId;
    if (id == null) return _workout;
    final saved = ref.watch(savedWorkoutsProvider).valueOrNull ?? const [];
    for (final w in [...Workout.templates, ...saved]) {
      if (w.id == id) return w;
    }
    return _workout;
  }

  /// Cues are only heard when voice announcements are on, so the label
  /// reflects both settings.
  static String _cueLabel(RunSettings? s) {
    if (s == null || !s.voiceAnnouncements || s.audioCueIntervalMeters <= 0) {
      return 'Cues: off';
    }
    final i = cueStepIndex(s.audioCueIntervalMeters, useMiles: s.useMiles);
    return 'Cues: every ${cueLabel(cueSteps[i], useMiles: s.useMiles)}';
  }

  /// off → every 1 unit (voice on) → every 0.5 unit → off (voice off).
  static RunSettings _nextCue(RunSettings s) {
    final one = cueMeters(1, useMiles: s.useMiles);
    if (!s.voiceAnnouncements || s.audioCueIntervalMeters <= 0) {
      return s.copyWith(voiceAnnouncements: true, audioCueIntervalMeters: one);
    }
    if (cueStepIndex(s.audioCueIntervalMeters, useMiles: s.useMiles) > 0) {
      return s.copyWith(
        audioCueIntervalMeters: cueMeters(0.5, useMiles: s.useMiles),
      );
    }
    return s.copyWith(voiceAnnouncements: false, audioCueIntervalMeters: one);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    // Loaded now so the workout's pace targets are ready at Start.
    ref.watch(fitnessSnapshotProvider);
    final workout = _effectiveWorkout(ref);
    final route = _effectiveRoute(ref);
    final autoLoop = _autoLoop(settings?.autoLoopDetection ?? true);
    final radius = settings?.loopRadiusMeters ?? 20;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpace.lg),
            Text('READY', style: AppText.sectionTitle),
            const SizedBox(height: 6),
            Text(
              'Start a run',
              style: AppText.title.copyWith(fontSize: 28, letterSpacing: -0.8),
            ),
            const SizedBox(height: AppSpace.lg),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                AppChip(
                  key: const Key('sport-chip'),
                  label: _sport.label,
                  icon: sportIcon(_sport),
                  selected: true,
                  trailing: '▾',
                  onTap: () async {
                    final s = await showSportPicker(
                      context,
                      selected: _sport,
                      gpsOnly: true,
                    );
                    if (s != null) setState(() => _sport = s);
                  },
                ),
                AppChip(
                  key: const Key('workout-chip'),
                  label: workout?.name ?? 'Free run',
                  icon: Icons.fitness_center_rounded,
                  selected: workout != null,
                  trailing: '▾',
                  onTap: () async {
                    final pick = await showWorkoutPicker(
                      context,
                      ref,
                      selected: workout,
                    );
                    if (pick != null && mounted) {
                      setState(() {
                        _picked = true;
                        _workout = pick.workout;
                      });
                    }
                  },
                ),
                AppChip(
                  key: const Key('route-chip'),
                  label: route?.name ?? 'No route',
                  icon: Icons.route_rounded,
                  selected: route != null,
                  trailing: '▾',
                  onTap: () async {
                    final pick = await showRoutePicker(
                      context,
                      ref,
                      selected: route,
                      useMiles: settings?.useMiles ?? false,
                    );
                    if (pick != null && mounted) {
                      setState(() {
                        _routePicked = true;
                        _route = pick.route;
                      });
                    }
                  },
                ),
                AppChip(
                  key: const Key('cue-chip'),
                  label: _cueLabel(settings),
                  icon: Icons.record_voice_over_outlined,
                  onTap: () =>
                      ref.read(settingsProvider.notifier).mutate(_nextCue),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            AppCard(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const StatusDot(color: AppColors.success, label: 'GPS'),
                      const Spacer(),
                      Text(
                        widget.useMiles ? 'Miles' : 'Kilometres',
                        style: AppText.caption.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  _InfoRow(
                    icon: Icons.emoji_events_outlined,
                    label: 'PR distances',
                    value: '${Distances.defaultPrDistances.length} tracked',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            _LoopModeSelector(
              autoLoop: autoLoop,
              radiusMeters: radius,
              onChanged: (value) => setState(() => _autoLoopOverride = value),
            ),
            const Spacer(),
            _StartButton(onTap: () => _startRun(ref, autoLoop: autoLoop)),
            const SizedBox(height: AppSpace.md),
            Center(
              child: Text(
                autoLoop
                    ? 'Loops are detected automatically when you return to the start.'
                    : 'Tap LOOP during your run to record each loop manually.',
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(fontSize: 10.5),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
          ],
        ),
      ),
    );
  }

  Future<void> _startRun(WidgetRef ref, {required bool autoLoop}) async {
    final outcome = await startRun(
      ref,
      autoLoopDetection: autoLoop,
      sport: _sport,
    );
    final route = _effectiveRoute(ref);
    if (outcome == StartOutcome.started && route != null) {
      ref.read(runControllerProvider).followRoute(route);
    }
    if (outcome == StartOutcome.started) {
      ref.read(pendingRouteProvider.notifier).state = null;
    }
    final workout = _effectiveWorkout(ref);
    if (outcome == StartOutcome.started && workout != null) {
      ref
          .read(runControllerProvider)
          .startWorkout(
            workout,
            ref.read(fitnessSnapshotProvider).valueOrNull?.paces,
          );
    }
    if (!mounted) return;
    final message = switch (outcome) {
      StartOutcome.started || StartOutcome.alreadyRecording => null,
      StartOutcome.permissionDenied =>
        'Location permission is required to record a run. '
            'Enable it in Settings > Apps > Aawara Run > Permissions.',
      StartOutcome.servicesDisabled =>
        'Location services are turned off. Turn on Location to record a run.',
    };
    if (message != null) _showStartFailure(message);
  }

  void _showStartFailure(String message) {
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

/// Lets the runner choose between automatic loop detection and a manual
/// button for this run only.
class _LoopModeSelector extends StatelessWidget {
  const _LoopModeSelector({
    required this.autoLoop,
    required this.radiusMeters,
    required this.onChanged,
  });

  final bool autoLoop;
  final double radiusMeters;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.loop_rounded,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpace.sm),
              Text(
                'LOOP COUNTING',
                style: AppText.label.copyWith(fontSize: 9.5),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ModeOption(
                    label: 'Automatic',
                    icon: Icons.autorenew_rounded,
                    selected: autoLoop,
                    onTap: () => onChanged(true),
                  ),
                ),
                Expanded(
                  child: _ModeOption(
                    label: 'Manual',
                    icon: Icons.touch_app_rounded,
                    selected: !autoLoop,
                    onTap: () => onChanged(false),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            autoLoop
                ? 'A loop is recorded each time you return within '
                      '${radiusMeters.round()} m of your start point.'
                : 'No automatic detection. Tap LOOP on the run screen to '
                      'close each loop yourself.',
            style: AppText.caption.copyWith(fontSize: 10.5, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.lime : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 13,
              color: selected ? AppColors.onLime : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppText.caption.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.onLime : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.textTertiary),
        const SizedBox(width: AppSpace.md),
        Text(label, style: AppText.body.copyWith(fontSize: 13)),
        const Spacer(),
        Text(value, style: AppText.bodyStrong.copyWith(fontSize: 13)),
      ],
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('start-button'),
      onTap: onTap,
      child: Container(
        height: 76,
        decoration: BoxDecoration(
          color: AppColors.lime,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [
            BoxShadow(
              color: AppColors.lime.withValues(alpha: 0.22),
              blurRadius: 28,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.play_arrow_rounded,
              color: AppColors.onLime,
              size: 30,
            ),
            const SizedBox(width: AppSpace.sm),
            Text(
              'START RUN',
              style: AppText.button.copyWith(fontSize: 17, letterSpacing: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

/// The active recording view.
class _ActiveRunView extends ConsumerWidget {
  const _ActiveRunView({
    required this.controller,
    required this.stats,
    required this.useMiles,
    required this.banners,
    required this.autoLoop,
    required this.showMap,
    required this.onToggleMap,
  });

  final RunController controller;
  final LiveStats stats;
  final bool useMiles;
  final List<_Banner> banners;
  final bool autoLoop;
  final bool showMap;
  final ValueChanged<bool> onToggleMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comparisons = controller.liveComparisons;
    final nextMilestone = stats.nextMilestoneMeters - stats.distanceMeters;

    return SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              _TopStatusBar(
                stats: stats,
                useMiles: useMiles,
                autoLoop: autoLoop,
              ),
              if (controller.sourceWarning != null)
                _SourceWarningBanner(message: controller.sourceWarning!),
              if (stats.route != null)
                _RouteBanner(status: stats.route!, useMiles: useMiles),
              if (stats.workout != null)
                _WorkoutBanner(
                  status: stats.workout!,
                  useMiles: useMiles,
                  onSkip: controller.skipStep,
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                child: Row(
                  children: [
                    AppChip(
                      label: 'Stats',
                      icon: Icons.speed_rounded,
                      selected: !showMap,
                      onTap: () => onToggleMap(false),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    AppChip(
                      label: 'Map',
                      icon: Icons.map_outlined,
                      selected: showMap,
                      onTap: () => onToggleMap(true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: showMap
                    ? _LiveMapView(stats: stats, useMiles: useMiles)
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.lg,
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: AppSpace.lg),
                            _HeroMetric(
                              label: 'Duration',
                              value: Fmt.duration(stats.elapsed),
                              color: AppColors.textPrimary,
                              size: 62,
                            ),
                            const SizedBox(height: AppSpace.xl),
                            _HeroMetric(
                              label: 'Distance',
                              value: Fmt.distance(
                                stats.distanceMeters,
                                useMiles: useMiles,
                              ),
                              unit: Fmt.unitLabel(useMiles: useMiles),
                              color: AppColors.lime,
                              size: 82,
                            ),
                            const SizedBox(height: AppSpace.xl),
                            stats.sport.showsSpeed
                                ? _HeroMetric(
                                    label: 'Speed',
                                    value: _speed(stats, useMiles),
                                    unit: useMiles ? 'MPH' : 'KM/H',
                                    color: AppColors.textPrimary,
                                    size: 54,
                                  )
                                : _HeroMetric(
                                    label: 'Current pace',
                                    value: Fmt.pace(
                                      stats.currentPaceSecondsPerKm,
                                      useMiles: useMiles,
                                    ),
                                    unit:
                                        '/${Fmt.unitLabel(useMiles: useMiles)}',
                                    color: AppColors.textPrimary,
                                    size: 54,
                                  ),
                            if (stats.heartRate != null) ...[
                              const SizedBox(height: AppSpace.lg),
                              _HeroMetric(
                                key: const Key('live-hr'),
                                label: 'Heart rate',
                                value: '${stats.heartRate}',
                                unit: 'BPM',
                                color: const Color(0xFFE5534B),
                                size: 44,
                              ),
                            ],
                            const SizedBox(height: AppSpace.xl),
                            _SecondaryStats(stats: stats, useMiles: useMiles),
                            const SizedBox(height: AppSpace.lg),
                            _NextMilestoneCard(
                              remaining: nextMilestone,
                              label: stats.nextMilestoneLabel,
                              useMiles: useMiles,
                            ),
                            if (comparisons.isNotEmpty) ...[
                              const SizedBox(height: AppSpace.md),
                              _LivePrStrip(
                                comparisons: comparisons,
                                useMiles: useMiles,
                              ),
                            ],
                            const SizedBox(height: AppSpace.md),
                            _LiveSplits(
                              controller: controller,
                              useMiles: useMiles,
                            ),
                            const SizedBox(height: AppSpace.md),
                            _RoutePreview(stats: stats),
                            const SizedBox(height: 120),
                          ],
                        ),
                      ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomControls(
              controller: controller,
              stats: stats,
              autoLoop: autoLoop,
            ),
          ),
          Positioned(
            top: 64,
            left: AppSpace.lg,
            right: AppSpace.lg,
            child: Column(
              children: [
                for (final banner in banners)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm),
                    child: _EventBanner(banner: banner),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when the run is recording without real GPS, so the runner knows the
/// distance is simulated rather than silently wrong.
class _SourceWarningBanner extends StatelessWidget {
  const _SourceWarningBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.lg,
        0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 14,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              '$message — using simulated GPS',
              style: AppText.caption.copyWith(
                fontSize: 10.5,
                color: AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopStatusBar extends StatelessWidget {
  const _TopStatusBar({
    required this.stats,
    required this.useMiles,
    required this.autoLoop,
  });

  final LiveStats stats;
  final bool useMiles;
  final bool autoLoop;

  @override
  Widget build(BuildContext context) {
    final qualityColor = switch (stats.quality) {
      GpsQuality.good => AppColors.success,
      GpsQuality.fair => AppColors.warning,
      GpsQuality.poor => AppColors.danger,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.sm,
      ),
      child: Row(
        children: [
          StatusDot(
            color: stats.isPaused ? AppColors.warning : AppColors.lime,
            label: stats.isAutoPaused
                ? 'AUTO-PAUSED'
                : stats.isPaused
                ? 'STOPPED'
                : 'RECORDING',
          ),
          const Spacer(),
          StatusDot(
            color: qualityColor,
            label: stats.accuracy > 0
                ? '${stats.accuracy.toStringAsFixed(0)}M'
                : 'GPS',
          ),
          const SizedBox(width: AppSpace.md),
          Row(
            children: [
              Icon(
                autoLoop ? Icons.autorenew_rounded : Icons.touch_app_rounded,
                size: 12,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: 3),
              Text(
                autoLoop ? 'AUTO' : 'MANUAL',
                style: AppText.label.copyWith(
                  fontSize: 9,
                  color: AppColors.textTertiary,
                ),
              ),
              if (stats.loopCount > 0) ...[
                const SizedBox(width: AppSpace.sm),
                const Icon(
                  Icons.loop_rounded,
                  size: 12,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 3),
                Text(
                  '${stats.loopCount}',
                  style: AppText.label.copyWith(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.size,
    this.unit,
  });

  final String label;
  final String value;
  final Color color;
  final double size;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: AppText.label.copyWith(fontSize: 10, letterSpacing: 2.2),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: AppText.hero(size: size, color: color),
            ),
            if (unit != null) ...[
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  unit!,
                  style: AppText.label.copyWith(
                    fontSize: 12,
                    letterSpacing: 0.6,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _SecondaryStats extends StatelessWidget {
  const _SecondaryStats({required this.stats, required this.useMiles});

  final LiveStats stats;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    // Two rows of three, matching the density of a dedicated running watch.
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SmallStat(
                label: 'Avg pace',
                value: Fmt.pace(stats.avgPaceSecondsPerKm, useMiles: useMiles),
                unit: '/${Fmt.unitLabelLower(useMiles: useMiles)}',
              ),
            ),
            Container(width: 1, height: 30, color: AppColors.hairline),
            Expanded(
              child: _SmallStat(
                label: 'Moving',
                value: Fmt.duration(stats.moving),
              ),
            ),
            Container(width: 1, height: 30, color: AppColors.hairline),
            Expanded(
              child: _SmallStat(
                label: 'Elev gain',
                value: '${stats.elevationGain.round()}',
                unit: 'M',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            Expanded(
              child: _SmallStat(
                label: 'Speed',
                value: stats.currentSpeedKmh.toStringAsFixed(1),
                unit: 'KM/H',
              ),
            ),
            Container(width: 1, height: 30, color: AppColors.hairline),
            Expanded(
              child: _SmallStat(
                label: 'Split',
                value: Fmt.distance(
                  stats.currentSplitMeters,
                  useMiles: useMiles,
                ),
                unit: Fmt.unitLabel(useMiles: useMiles),
              ),
            ),
            Container(width: 1, height: 30, color: AppColors.hairline),
            Expanded(
              child: _SmallStat(
                label: 'Loops',
                value: '${stats.loopCount}',
                unit: stats.lapCount > 0 ? '${stats.lapCount} LAP' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SmallStat extends StatelessWidget {
  const _SmallStat({required this.label, required this.value, this.unit});

  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label.toUpperCase(), style: AppText.label.copyWith(fontSize: 9)),
        const SizedBox(height: 4),
        // Scale down rather than overflow on narrow phones (~384 dp wide).
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: AppText.metric(size: 22)),
              if (unit != null)
                Text(unit!, style: AppText.label.copyWith(fontSize: 9)),
            ],
          ),
        ),
      ],
    );
  }
}

class _NextMilestoneCard extends StatelessWidget {
  const _NextMilestoneCard({
    required this.remaining,
    required this.label,
    required this.useMiles,
  });

  final double remaining;
  final String label;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.limeWash,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.flag_rounded,
              size: 15,
              color: AppColors.lime,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NEXT MILESTONE',
                style: AppText.label.copyWith(fontSize: 9),
              ),
              const SizedBox(height: 2),
              Text(
                '$label · ${Fmt.distance(remaining, useMiles: useMiles, decimals: 2)} '
                '${Fmt.unitLabelLower(useMiles: useMiles)} to go',
                style: AppText.bodyStrong.copyWith(fontSize: 12.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LivePrStrip extends StatelessWidget {
  const _LivePrStrip({required this.comparisons, required this.useMiles});

  final List<LivePrComparison> comparisons;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final shown = comparisons.take(3).toList();
    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: shown.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
        itemBuilder: (context, i) {
          final c = shown[i];
          final ahead = c.isAhead;
          final color = ahead ? AppColors.lime : AppColors.warning;
          return Container(
            width: 132,
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(
                      c.label,
                      style: AppText.label.copyWith(
                        fontSize: 9,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      ahead
                          ? Icons.trending_down_rounded
                          : Icons.trending_up_rounded,
                      size: 12,
                      color: color,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  Fmt.signedSeconds(c.deltaSeconds),
                  style: AppText.metric(size: 20, color: color),
                ),
                Text(
                  ahead ? 'ahead of PR' : 'behind PR',
                  style: AppText.caption.copyWith(fontSize: 9),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Completed splits so far, shown as a compact bar list during the run.
class _LiveSplits extends StatelessWidget {
  const _LiveSplits({required this.controller, required this.useMiles});

  final RunController controller;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final splits = controller.liveSplits;
    if (splits.isEmpty) return const SizedBox.shrink();

    final complete = splits.where((s) => !s.isPartial).toList();
    if (complete.isEmpty) return const SizedBox.shrink();

    final paces = complete.map((s) => s.paceSecondsPerKm).toList();
    final fastest = paces.reduce((a, b) => a < b ? a : b);

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('SPLITS', style: AppText.sectionTitle),
              const Spacer(),
              Text(
                '${complete.length} ${useMiles ? 'MI' : 'KM'}',
                style: AppText.label.copyWith(fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          for (final s in complete.reversed.take(3))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    child: Text(
                      '${s.index}',
                      style: AppText.metric(
                        size: 13,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 46,
                    child: Text(
                      Fmt.duration(s.duration),
                      style: AppText.body.copyWith(fontSize: 12),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    Fmt.pace(s.paceSecondsPerKm, useMiles: useMiles),
                    style: AppText.metric(
                      size: 15,
                      color: s.paceSecondsPerKm == fastest
                          ? AppColors.lime
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                    style: AppText.label.copyWith(fontSize: 8),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RoutePreview extends ConsumerWidget {
  const _RoutePreview({required this.stats});

  final LiveStats stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final source = TileSource.forStyle(settings?.mapStyle ?? MapStyle.dark);
    final online = settings?.useOnlineMaps ?? true;

    if (!online) {
      return RouteMap(
        points: stats.track,
        guide: stats.route?.points,
        height: 150,
        strokeWidth: 2.4,
        padding: 16,
      );
    }

    return RouteMapView(
      points: stats.track,
      guide: stats.route?.points,
      height: 150,
      source: source,
      followLatest: true,
      padding: const EdgeInsets.all(24),
      tileCache: ref.watch(tileCacheProvider).valueOrNull,
    );
  }
}

class _BottomControls extends StatelessWidget {
  const _BottomControls({
    required this.controller,
    required this.stats,
    required this.autoLoop,
  });

  final RunController controller;
  final LiveStats stats;
  final bool autoLoop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.lg,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.bg.withValues(alpha: 0.0),
            AppColors.bg.withValues(alpha: 0.92),
            AppColors.bg,
          ],
        ),
      ),
      child: stats.isPaused ? _paused(context) : _running(),
    );
  }

  /// Running: one big Pause, with lap/loop beside it.
  Widget _running() {
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: _ControlButton(
            icon: autoLoop ? Icons.flag_outlined : Icons.loop_rounded,
            label: autoLoop ? 'LAP' : 'LOOP',
            onTap: autoLoop ? controller.lap : controller.manualLoop,
            // In manual mode the loop button is the primary action.
            primary: !autoLoop,
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: _BigButton(
            key: const Key('pause-button'),
            icon: Icons.pause_rounded,
            label: 'Pause',
            color: AppColors.surfaceHigh,
            textColor: AppColors.textPrimary,
            onTap: controller.pause,
          ),
        ),
      ],
    );
  }

  /// Paused ("Stopped"): Resume or Finish.
  Widget _paused(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _BigButton(
            icon: Icons.play_arrow_rounded,
            label: 'Resume',
            color: AppColors.lime,
            textColor: AppColors.onLime,
            onTap: controller.resume,
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: _BigButton(
            icon: Icons.stop_rounded,
            label: 'Finish',
            color: AppColors.surfaceHigh,
            textColor: AppColors.textPrimary,
            onTap: () => _finish(context),
          ),
        ),
      ],
    );
  }

  /// Finish never stores anything by itself: it pauses and opens the Save
  /// screen, where Back resumes and discarding needs a confirm.
  void _finish(BuildContext context) {
    controller.prepareToFinish();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SaveActivityScreen.newRecording(),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: textColor, size: 24),
              const SizedBox(width: AppSpace.sm),
              Text(
                label,
                style: AppText.button.copyWith(
                  fontSize: 16,
                  letterSpacing: 0.6,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Live map filling the screen, with a compact stats card on top.
class _LiveMapView extends ConsumerWidget {
  const _LiveMapView({required this.stats, required this.useMiles});

  final LiveStats stats;
  final bool useMiles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final source = TileSource.forStyle(settings?.mapStyle ?? MapStyle.dark);
    final online = settings?.useOnlineMaps ?? true;
    return LayoutBuilder(
      key: const Key('live-map'),
      builder: (context, constraints) => Stack(
        children: [
          Positioned.fill(
            child: online
                ? RouteMapView(
                    points: stats.track,
                    guide: stats.route?.points,
                    height: constraints.maxHeight,
                    source: source,
                    followLatest: true,
                    borderRadius: 0,
                    tileCache: ref.watch(tileCacheProvider).valueOrNull,
                  )
                : RouteMap(
                    points: stats.track,
                    guide: stats.route?.points,
                    height: constraints.maxHeight,
                    strokeWidth: 3,
                    padding: 24,
                  ),
          ),
          Positioned(
            left: AppSpace.lg,
            right: AppSpace.lg,
            bottom: 104,
            child: AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: MetricBlock(
                      label: 'Time',
                      value: Fmt.duration(stats.elapsed),
                      valueSize: 26,
                    ),
                  ),
                  Expanded(
                    child: MetricBlock(
                      label: stats.sport.showsSpeed ? 'Speed' : 'Pace',
                      value: stats.sport.showsSpeed
                          ? _speed(stats, useMiles)
                          : Fmt.pace(
                              stats.avgPaceSecondsPerKm,
                              useMiles: useMiles,
                            ),
                      valueSize: 26,
                    ),
                  ),
                  Expanded(
                    child: MetricBlock(
                      label: 'Distance',
                      value: Fmt.distance(
                        stats.distanceMeters,
                        useMiles: useMiles,
                      ),
                      unit: Fmt.unitLabel(useMiles: useMiles),
                      valueSize: 26,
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

/// Average speed for speed sports, in km/h or mph.
String _speed(LiveStats stats, bool useMiles) {
  final kmh = stats.currentSpeedKmh;
  final v = useMiles ? kmh / 1.609344 : kmh;
  return v.toStringAsFixed(1);
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: primary ? AppColors.lime : AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: primary ? AppColors.lime : AppColors.hairline,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: primary ? AppColors.onLime : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppText.label.copyWith(
                  fontSize: 9.5,
                  color: primary ? AppColors.onLime : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventBanner extends StatelessWidget {
  const _EventBanner({required this.banner});

  final _Banner banner;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, -12 * (1 - t)),
          child: child,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        decoration: BoxDecoration(
          color: banner.accent ? AppColors.lime : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              banner.accent
                  ? Icons.emoji_events_rounded
                  : Icons.check_circle_rounded,
              size: 17,
              color: banner.accent ? AppColors.onLime : AppColors.lime,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    banner.title,
                    style: AppText.bodyStrong.copyWith(
                      fontSize: 12.5,
                      color: banner.accent
                          ? AppColors.onLime
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    banner.subtitle,
                    style: AppText.caption.copyWith(
                      fontSize: 10.5,
                      color: banner.accent
                          ? AppColors.onLime.withValues(alpha: 0.7)
                          : AppColors.textSecondary,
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

/// The current workout step: what it is, what's left, and the target.
class _WorkoutBanner extends StatelessWidget {
  const _WorkoutBanner({
    required this.status,
    required this.useMiles,
    required this.onSkip,
  });

  final WorkoutStatus status;
  final bool useMiles;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    final target = status.target;
    final left = status.isDistance
        ? (status.remainingMeters >= 1000
              ? '${Fmt.distance(status.remainingMeters, useMiles: useMiles)} $unit'
              : '${status.remainingMeters.round()} m')
        : Fmt.duration(status.remainingTime);
    return Container(
      key: const Key('workout-banner'),
      margin: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        0,
        AppSpace.lg,
        AppSpace.sm,
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.sm,
        AppSpace.md,
      ),
      decoration: BoxDecoration(
        color: status.kind == 'work'
            ? AppColors.lime.withValues(alpha: 0.12)
            : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: status.kind == 'work' ? AppColors.lime : AppColors.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${status.name} · step ${status.step} of ${status.steps}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(fontSize: 11),
                    ),
                    Text(
                      status.done ? 'Workout complete' : status.label,
                      style: AppText.title.copyWith(fontSize: 22),
                    ),
                  ],
                ),
              ),
              if (!status.done) ...[
                Text(left, style: AppText.metric(size: 28)),
                TextButton(
                  key: const Key('workout-skip'),
                  onPressed: onSkip,
                  child: const Text('Skip'),
                ),
              ],
            ],
          ),
          if (!status.done) ...[
            if (target != null)
              Text(
                'Target ${Fmt.pace(target.$1, useMiles: useMiles)}–'
                '${Fmt.pace(target.$2, useMiles: useMiles)} /$unit',
                style: AppText.caption,
              ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: status.progress,
                minHeight: 5,
                color: AppColors.lime,
                backgroundColor: AppColors.surfaceHigh,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The route being followed: distance to go, or a warning when off it.
class _RouteBanner extends StatelessWidget {
  const _RouteBanner({required this.status, required this.useMiles});

  final RouteStatus status;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    final (icon, color, line) = status.finished
        ? (Icons.flag_rounded, AppColors.lime, 'Route complete')
        : status.offRoute
        ? (
            Icons.wrong_location_outlined,
            AppColors.danger,
            'Off route · ${status.offBy.round()} m away',
          )
        : !status.started
        ? (
            Icons.near_me_outlined,
            AppColors.textSecondary,
            'Head to the route · '
                '${Fmt.distance(status.remaining, useMiles: useMiles)} $unit',
          )
        : (
            Icons.route_rounded,
            AppColors.lime,
            '${Fmt.distance(status.remaining, useMiles: useMiles)} $unit to go',
          );
    return Container(
      key: const Key('route-banner'),
      margin: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        0,
        AppSpace.lg,
        AppSpace.sm,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.name,
                  style: AppText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(line, style: AppText.bodyStrong.copyWith(color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
