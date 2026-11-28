import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../application/run_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/maps/tile_prefetcher.dart';
import '../../data/maps/tile_sources.dart';
import '../../domain/models/cue_steps.dart';
import '../widgets/backup_flow.dart';
import 'sensor_screen.dart';
import '../widgets/common.dart';
import '../widgets/import_flow.dart';
import '../widgets/rebuild_progress.dart';
import '../../application/weekly_summary_service.dart';

/// Settings: units, GPS behaviour, loop detection, announcements.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Settings'),
      ),
      body: settingsAsync.when(
        data: (settings) => ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.sm,
            AppSpace.lg,
            AppSpace.xxl,
          ),
          children: [
            const SectionHeader(title: 'Units'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SegmentedRow(
                    label: 'Distance units',
                    options: const ['Kilometres', 'Miles'],
                    selectedIndex: settings.useMiles ? 1 : 0,
                    onChanged: (i) => notifier.setUseMiles(i == 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),

            const SectionHeader(title: 'Recording'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SwitchRow(
                    key: const Key('setting-autopause-run'),
                    label: 'Auto-pause for runs',
                    subtitle: 'Pause the timer when you stop moving',
                    value: settings.autoPauseRun,
                    onChanged: (v) =>
                        notifier.mutate((s) => s.copyWith(autoPauseRun: v)),
                  ),
                  const _Divider(),
                  _SwitchRow(
                    key: const Key('setting-autopause-ride'),
                    label: 'Auto-pause for rides',
                    subtitle: 'Pause at traffic lights and stops',
                    value: settings.autoPauseRide,
                    onChanged: (v) =>
                        notifier.mutate((s) => s.copyWith(autoPauseRide: v)),
                  ),
                  const _Divider(),
                  _SwitchRow(
                    key: const Key('setting-keep-awake'),
                    label: 'Keep screen on while recording',
                    subtitle: 'Stops the phone sleeping mid-run',
                    value: settings.keepScreenOn,
                    onChanged: (v) =>
                        notifier.mutate((s) => s.copyWith(keepScreenOn: v)),
                  ),
                  const _Divider(),
                  _SwitchRow(
                    label: 'Automatic loop detection',
                    subtitle: 'Detect when you return to your starting point',
                    value: settings.autoLoopDetection,
                    onChanged: notifier.setAutoLoop,
                  ),
                  const _Divider(),
                  _SliderRow(
                    label: 'Loop detection radius',
                    value: settings.loopRadiusMeters,
                    min: 1,
                    max: 60,
                    suffix: 'm',
                    onChanged: notifier.setLoopRadius,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),

            const SectionHeader(title: 'Voice and alerts'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SwitchRow(
                    label: 'Voice announcements',
                    subtitle: 'Speak your distance, time and pace aloud',
                    value: settings.voiceAnnouncements,
                    onChanged: notifier.setVoice,
                  ),
                  const _Divider(),
                  _SegmentedRow(
                    label: 'Speak every',
                    enabled: settings.voiceAnnouncements,
                    options: [
                      for (final step in cueSteps)
                        cueLabel(step, useMiles: settings.useMiles),
                    ],
                    selectedIndex: cueStepIndex(
                      settings.audioCueIntervalMeters,
                      useMiles: settings.useMiles,
                    ),
                    onChanged: (i) => notifier.mutate(
                      (s) => s.copyWith(
                        audioCueIntervalMeters: cueMeters(
                          cueSteps[i],
                          useMiles: s.useMiles,
                        ),
                      ),
                    ),
                  ),
                  const _Divider(),
                  _SwitchRow(
                    label: 'Announce pause and resume',
                    subtitle: 'Say when the timer stops and starts again',
                    value: settings.announceStatus,
                    onChanged: (v) =>
                        notifier.mutate((s) => s.copyWith(announceStatus: v)),
                  ),
                  const _Divider(),
                  _SwitchRow(
                    label: 'Milestone banners',
                    subtitle: 'Show a banner when you cross a milestone',
                    value: settings.milestoneNotifications,
                    onChanged: notifier.setMilestoneNotifications,
                  ),
                  const _Divider(),
                  _SwitchRow(
                    key: const Key('setting-weekly'),
                    label: 'Weekly summary',
                    subtitle: 'Monday morning: last week\'s totals',
                    value: settings.weeklySummary,
                    onChanged: (on) async {
                      final weekly = ref.read(weeklyNotifierProvider);
                      if (!on) {
                        await notifier.mutate(
                          (s) => s.copyWith(weeklySummary: false),
                        );
                        await weekly.cancel();
                        return;
                      }
                      final messenger = ScaffoldMessenger.of(context);
                      if (!await weekly.requestPermission()) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Notifications are off for Aawara Run, so the '
                              'weekly summary can\'t be shown',
                            ),
                          ),
                        );
                        return;
                      }
                      await notifier.mutate(
                        (s) => s.copyWith(weeklySummary: true),
                      );
                      await rescheduleWeeklySummary(ref.read);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),

            const SectionHeader(title: 'Map'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SwitchRow(
                    label: 'Online map tiles',
                    subtitle: 'Show street maps when internet is available',
                    value: settings.useOnlineMaps,
                    onChanged: notifier.setUseOnlineMaps,
                  ),
                  const _Divider(),
                  _MapStyleRow(
                    selected: settings.mapStyle,
                    enabled: settings.useOnlineMaps,
                    onChanged: notifier.setMapStyle,
                  ),
                  const _Divider(),
                  const _TileCacheRow(),
                  const _Divider(),
                  const _OfflineAreaRow(),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),

            const SectionHeader(title: 'Training'),
            AppCard(
              padding: EdgeInsets.zero,
              child: _ActionRow(
                key: const Key('setting-threshold'),
                label: 'Threshold pace',
                subtitle: _thresholdLabel(
                  settings.thresholdPaceOverride,
                  ref
                      .watch(fitnessSnapshotProvider)
                      .valueOrNull
                      ?.paces
                      .threshold,
                  settings.useMiles,
                ),
                icon: Icons.speed_rounded,
                onTap: () => _editThreshold(context, ref, settings),
              ),
            ),
            const SizedBox(height: AppSpace.xl),

            const SectionHeader(title: 'Heart rate'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ActionRow(
                    key: const Key('setting-sensor'),
                    label: 'Heart rate monitor',
                    subtitle:
                        settings.hrSensorName ??
                        'None paired · WHOOP, chest straps, armbands',
                    icon: Icons.bluetooth_rounded,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SensorScreen()),
                    ),
                  ),
                  const _Divider(),
                  _ActionRow(
                    key: const Key('setting-max-hr'),
                    label: 'Max heart rate',
                    subtitle: settings.maxHeartRate == null
                        ? 'Automatic: the highest in your activities, or 190'
                        : '${settings.maxHeartRate} bpm · sets your heart-rate zones',
                    icon: Icons.favorite_border_rounded,
                    onTap: () => _editHeartRate(
                      context,
                      title: 'Max heart rate',
                      value: settings.maxHeartRate,
                      min: 120,
                      max: 230,
                      onSave: (v) =>
                          notifier.mutate((s) => s.copyWith(maxHeartRate: v)),
                    ),
                  ),
                  const _Divider(),
                  _ActionRow(
                    key: const Key('setting-rest-hr'),
                    label: 'Resting heart rate',
                    subtitle: settings.restingHeartRate == null
                        ? 'Automatic: 60 bpm · used for the effort score'
                        : '${settings.restingHeartRate} bpm · used for the effort score',
                    icon: Icons.bedtime_outlined,
                    onTap: () => _editHeartRate(
                      context,
                      title: 'Resting heart rate',
                      value: settings.restingHeartRate,
                      min: 30,
                      max: 110,
                      onSave: (v) => notifier.mutate(
                        (s) => s.copyWith(restingHeartRate: v),
                      ),
                    ),
                  ),
                  const _Divider(),
                  _SwitchRow(
                    key: const Key('setting-hc-write'),
                    label: 'Send runs to Health Connect',
                    subtitle:
                        'Saved activities appear in Samsung Health, Google Fit and others',
                    value: settings.healthConnectWrite,
                    onChanged: (on) async {
                      if (!on) {
                        await notifier.mutate(
                          (s) => s.copyWith(healthConnectWrite: false),
                        );
                        return;
                      }
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await ref
                          .read(healthSyncProvider)
                          .requestAccess();
                      if (ok) {
                        await notifier.mutate(
                          (s) => s.copyWith(healthConnectWrite: true),
                        );
                      } else {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Health Connect access wasn't given, so runs stay in Aawara only",
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),

            const SectionHeader(title: 'Records'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ActionRow(
                    label: 'Rebuild records',
                    subtitle: 'Recompute PRs from stored GPS data',
                    icon: Icons.refresh_rounded,
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final custom =
                          ref
                              .read(settingsProvider)
                              .valueOrNull
                              ?.customPrDistances ??
                          const <double>[];
                      final n = await withRebuildProgress(
                        context,
                        (onProgress) => ref
                            .read(recordsServiceProvider)
                            .rebuildAll(
                              customDistances: custom,
                              onProgress: onProgress,
                            ),
                      );
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            'Rebuilt records from $n ${n == 1 ? 'run' : 'runs'}',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),

            const SectionHeader(title: 'Import'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ActionRow(
                    key: const Key('import-archive'),
                    label: 'Import from Strava',
                    subtitle:
                        'Your whole history, from the archive Strava '
                        'emails you (strava.com › Settings › My Account)',
                    icon: Icons.history_rounded,
                    onTap: () => runArchiveImport(context, ref),
                  ),
                  const _Divider(),
                  _ActionRow(
                    key: const Key('import-file'),
                    label: 'Import a file',
                    subtitle: 'GPX, FIT or TCX from any app or watch',
                    icon: Icons.upload_file_rounded,
                    onTap: () => runFileImport(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),

            const SectionHeader(title: 'Backup'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ActionRow(
                    key: const Key('backup-now'),
                    label: 'Back up now',
                    subtitle: lastBackupLabel(
                      ref.watch(lastBackupProvider).valueOrNull,
                    ),
                    icon: Icons.backup_outlined,
                    onTap: () => runBackup(context, ref),
                  ),
                  const _Divider(),
                  _ActionRow(
                    key: const Key('backup-restore'),
                    label: 'Restore from backup',
                    subtitle: 'Replaces everything on this phone',
                    icon: Icons.settings_backup_restore_rounded,
                    onTap: () => runRestore(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),

            const SectionHeader(title: 'About'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.lime,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.directions_run_rounded,
                          size: 18,
                          color: AppColors.onLime,
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aawara Run',
                              style: AppText.bodyStrong.copyWith(fontSize: 14),
                            ),
                            Text(
                              'Version 1.0.0 · Offline only',
                              style: AppText.caption.copyWith(fontSize: 10.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  Text(
                    'All data stays on this device. No account, no cloud, '
                    'no network required for recording or analytics. '
                    'Back up to a file to move it to another phone.',
                    style: AppText.body.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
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

/// Lets the user pre-download the map around their current location so the
/// area works with no signal — the common case for a repeated home route.
class _OfflineAreaRow extends ConsumerStatefulWidget {
  const _OfflineAreaRow();

  @override
  ConsumerState<_OfflineAreaRow> createState() => _OfflineAreaRowState();
}

class _OfflineAreaRowState extends ConsumerState<_OfflineAreaRow> {
  bool _downloading = false;
  PrefetchProgress? _progress;
  String? _error;

  Future<void> _download() async {
    setState(() {
      _downloading = true;
      _error = null;
      _progress = null;
    });

    try {
      final cache = await ref.read(tileCacheProvider.future);
      if (cache == null) {
        setState(() {
          _downloading = false;
          _error = 'Cache unavailable on this device';
        });
        return;
      }

      // Centre on the most recent activity, falling back to the device fix.
      final centre = await _centrePoint();
      if (centre == null) {
        setState(() {
          _downloading = false;
          _error = 'No location yet — record a run first';
        });
        return;
      }

      final settings = ref.read(settingsProvider).valueOrNull;
      final source = TileSource.forStyle(settings?.mapStyle ?? MapStyle.dark);
      final prefetcher = TilePrefetcher(store: cache.store);
      final tiles = prefetcher.tilesForArea(
        lat: centre.$1,
        lon: centre.$2,
        radiusMeters: 1500,
      );

      await for (final progress in prefetcher.download(
        tiles: tiles,
        source: source,
      )) {
        if (!mounted) return;
        setState(() => _progress = progress);
      }

      ref.invalidate(tileCacheStatsProvider);
      if (!mounted) return;
      setState(() => _downloading = false);

      // Report the real outcome. Claiming success while tiles failed is how
      // a broken download looks like a working one.
      final progress = _progress;
      final saved = (progress?.done ?? 0) - (progress?.failed ?? 0);
      final failed = progress?.failed ?? 0;

      final message = failed == 0
          ? 'Saved $saved tiles for offline use'
          : saved == 0
          ? 'Download failed — check your connection'
          : 'Saved $saved tiles, $failed failed';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: failed == 0
              ? null
              : AppColors.warning.withValues(alpha: 0.9),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = 'Download failed';
      });
    }
  }

  /// Uses the newest activity's start point, or the live GPS fix.
  Future<(double, double)?> _centrePoint() async {
    final activities = await ref
        .read(activityRepositoryProvider)
        .allActivities();
    if (activities.isNotEmpty) {
      final points = await ref
          .read(activityRepositoryProvider)
          .pointsFor(activities.first.id);
      if (points.isNotEmpty) return (points.first.lat, points.first.lon);
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return (position.latitude, position.longitude);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return Padding(
      padding: const EdgeInsets.all(AppSpace.lg),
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
                      'Download this area',
                      style: AppText.bodyStrong.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _error ??
                          'Save a 1.5 km radius around your last run for '
                              'offline maps',
                      style: AppText.caption.copyWith(
                        fontSize: 10.5,
                        color: _error != null
                            ? AppColors.warning
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              TextButton(
                onPressed: _downloading ? null : _download,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.lime,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
                  minimumSize: const Size(0, 34),
                ),
                child: _downloading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.lime,
                        ),
                      )
                    : const Text('Download', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: AppSpace.md),
            ProgressBar(value: progress.fraction, height: 4),
            const SizedBox(height: 6),
            Text(
              '${progress.done} / ${progress.total} tiles'
              '${progress.failed > 0 ? ' · ${progress.failed} failed' : ''}',
              style: AppText.caption.copyWith(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shows how much map data is cached locally and lets the user clear it.
class _TileCacheRow extends ConsumerStatefulWidget {
  const _TileCacheRow();

  @override
  ConsumerState<_TileCacheRow> createState() => _TileCacheRowState();
}

class _TileCacheRowState extends ConsumerState<_TileCacheRow> {
  bool _busy = false;

  Future<void> _clear() async {
    setState(() => _busy = true);
    final cache = await ref.read(tileCacheProvider.future);
    await cache?.clear();
    ref.invalidate(tileCacheStatsProvider);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Cached map tiles cleared')));
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(tileCacheStatsProvider).valueOrNull;
    final count = stats?.count ?? 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.md,
        AppSpace.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cached map tiles',
                  style: AppText.bodyStrong.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  stats == null
                      ? 'Keeps your usual routes available offline'
                      : stats.persistent
                      ? '${stats.sizeLabel} · $count tiles kept for offline use'
                      : '${stats.sizeLabel} · $count tiles (this session only)',
                  style: AppText.caption.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          TextButton(
            onPressed: _busy || count == 0 ? null : _clear,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.lime,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              minimumSize: const Size(0, 34),
            ),
            child: _busy
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.lime,
                    ),
                  )
                : const Text('Clear', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _MapStyleRow extends StatelessWidget {
  const _MapStyleRow({
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final MapStyle selected;
  final bool enabled;
  final ValueChanged<MapStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Map style', style: AppText.bodyStrong.copyWith(fontSize: 13)),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                for (final style in MapStyle.values) ...[
                  Expanded(
                    child: GestureDetector(
                      onTap: enabled ? () => onChanged(style) : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: style == selected
                              ? AppColors.lime
                              : AppColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              TileSource.forStyle(style).label,
                              style: AppText.caption.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: style == selected
                                    ? AppColors.onLime
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (style != MapStyle.values.last)
                    const SizedBox(width: AppSpace.sm),
                ],
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              'Tiles load from OpenStreetMap-based providers. Without a '
              'connection the route is drawn from GPS coordinates alone.',
              style: AppText.caption.copyWith(fontSize: 10.5, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 1,
      color: AppColors.hairline,
      indent: AppSpace.lg,
      endIndent: AppSpace.lg,
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.md,
        AppSpace.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.bodyStrong.copyWith(fontSize: 13)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.caption.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.onLime,
            activeTrackColor: AppColors.lime,
            inactiveThumbColor: AppColors.textTertiary,
            inactiveTrackColor: AppColors.surfaceHigh,
          ),
        ],
      ),
    );
  }
}

class _SegmentedRow extends StatelessWidget {
  const _SegmentedRow({
    required this.label,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.bodyStrong.copyWith(fontSize: 13)),
          const SizedBox(height: AppSpace.md),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                for (var i = 0; i < options.length; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: enabled ? () => onChanged(i) : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: i == selectedIndex
                              ? AppColors.lime
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Center(
                          child: Text(
                            options[i],
                            style: AppText.caption.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: i == selectedIndex
                                  ? AppColors.onLime
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return enabled ? row : Opacity(opacity: 0.4, child: row);
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.suffix,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String suffix;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong.copyWith(fontSize: 13),
                ),
              ),
              Text(
                '${value.round()}$suffix',
                style: AppText.metric(size: 16, color: AppColors.lime),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.lime,
              inactiveTrackColor: AppColors.surfaceHigh,
              thumbColor: AppColors.lime,
              overlayColor: AppColors.lime.withValues(alpha: 0.12),
              trackHeight: 3,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: (max - min).round(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: AppColors.textSecondary),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppText.bodyStrong.copyWith(fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppText.caption.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

String _thresholdLabel(double? set, double? auto, bool useMiles) {
  final unit = Fmt.unitLabelLower(useMiles: useMiles);
  if (set != null) {
    return 'Set by you: ${Fmt.pace(set, useMiles: useMiles)} /$unit · sets your pace zones';
  }
  if (auto != null) {
    return 'From your fitness: ${Fmt.pace(auto, useMiles: useMiles)} /$unit · tap to set your own';
  }
  return 'Run 3 km or more, or tap to set it yourself';
}

/// "5:30" → 330 seconds per km (or per mile when [useMiles]).
double? _parsePace(String text, bool useMiles) {
  final m = RegExp(r'^\s*(\d{1,2}):(\d{2})\s*$').firstMatch(text);
  if (m == null) return null;
  final sec = int.parse(m[1]!) * 60 + int.parse(m[2]!);
  if (int.parse(m[2]!) > 59 || sec < 120 || sec > 1200) return null;
  return useMiles ? sec / 1.609344 : sec.toDouble();
}

Future<void> _editThreshold(
  BuildContext context,
  WidgetRef ref,
  RunSettings settings,
) {
  final notifier = ref.read(settingsProvider.notifier);
  return showDialog<void>(
    context: context,
    builder: (_) => _ThresholdDialog(
      settings: settings,
      onSave: (pace) =>
          notifier.mutate((s) => s.copyWith(thresholdPaceOverride: pace)),
      onAuto: () =>
          notifier.mutate((s) => s.copyWith(clearThresholdOverride: true)),
    ),
  );
}

class _ThresholdDialog extends StatefulWidget {
  const _ThresholdDialog({
    required this.settings,
    required this.onSave,
    required this.onAuto,
  });

  final RunSettings settings;
  final void Function(double pace) onSave;
  final VoidCallback onAuto;

  @override
  State<_ThresholdDialog> createState() => _ThresholdDialogState();
}

class _ThresholdDialogState extends State<_ThresholdDialog> {
  late final _controller = TextEditingController(
    text: widget.settings.thresholdPaceOverride == null
        ? ''
        : Fmt.pace(
            widget.settings.thresholdPaceOverride!,
            useMiles: widget.settings.useMiles,
          ),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useMiles = widget.settings.useMiles;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Threshold pace'),
      content: TextField(
        key: const Key('threshold-field'),
        controller: _controller,
        keyboardType: TextInputType.datetime,
        decoration: InputDecoration(
          labelText: 'Pace per ${Fmt.unitLabelLower(useMiles: useMiles)}',
          hintText: '5:30',
          helperText: 'The pace you could hold for about an hour',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          key: const Key('threshold-auto'),
          onPressed: () {
            widget.onAuto();
            Navigator.of(context).pop();
          },
          child: const Text('Use automatic'),
        ),
        FilledButton(
          key: const Key('threshold-save'),
          onPressed: () {
            final pace = _parsePace(_controller.text, useMiles);
            if (pace == null) {
              setState(() => _error = 'Enter a pace like 5:30');
              return;
            }
            widget.onSave(pace);
            Navigator.of(context).pop();
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

Future<void> _editHeartRate(
  BuildContext context, {
  required String title,
  required int? value,
  required int min,
  required int max,
  required void Function(int) onSave,
}) => showDialog<void>(
  context: context,
  builder: (_) => _HeartRateDialog(
    title: title,
    value: value,
    min: min,
    max: max,
    onSave: onSave,
  ),
);

class _HeartRateDialog extends StatefulWidget {
  const _HeartRateDialog({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onSave,
  });

  final String title;
  final int? value;
  final int min;
  final int max;
  final void Function(int) onSave;

  @override
  State<_HeartRateDialog> createState() => _HeartRateDialogState();
}

class _HeartRateDialogState extends State<_HeartRateDialog> {
  late final _controller = TextEditingController(
    text: widget.value?.toString() ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(widget.title),
      content: TextField(
        key: const Key('hr-field'),
        controller: _controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Beats per minute',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('hr-save'),
          onPressed: () {
            final v = int.tryParse(_controller.text.trim());
            if (v == null || v < widget.min || v > widget.max) {
              setState(
                () => _error = 'Between ${widget.min} and ${widget.max}',
              );
              return;
            }
            widget.onSave(v);
            Navigator.of(context).pop();
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
