import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/maps/tile_sources.dart';
import '../../domain/engines/track_sampler.dart';
import '../../domain/models/activity_track.dart';
import '../../domain/models/sport.dart';
import '../app_shell.dart';
import '../app_tabs.dart';
import 'activity_detail_screen.dart';
import 'routes_screen.dart';

/// Maps tab: every route you have recorded, drawn on one map. Routes you
/// repeat overlap and glow brighter. Works offline: when tiles are
/// unavailable the lines are drawn on the plain background.
class HeatmapScreen extends ConsumerStatefulWidget {
  const HeatmapScreen({super.key});

  @override
  ConsumerState<HeatmapScreen> createState() => _HeatmapScreenState();
}

class _HeatmapScreenState extends ConsumerState<HeatmapScreen> {
  SportType? _sport; // null = all sports
  bool _tilesFailed = false;

  @override
  Widget build(BuildContext context) {
    final tracks = ref.watch(heatmapTracksProvider);
    return ColoredBox(
      color: AppColors.bg,
      child: tracks.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.lime),
        ),
        error: (e, _) => Center(child: Text('$e', style: AppText.caption)),
        data: (all) => all.isEmpty ? const _EmptyHeatmap() : _map(all),
      ),
    );
  }

  Widget _map(List<ActivityTrack> all) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final source = TileSource.forStyle(settings?.mapStyle ?? MapStyle.dark);
    final online = (settings?.useOnlineMaps ?? true) && !_tilesFailed;
    final cache = ref.watch(tileCacheProvider).valueOrNull;

    final sports = {for (final t in all) t.sport}.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final shown = _sport == null
        ? all
        : all.where((t) => t.sport == _sport).toList();
    final allPoints = [
      for (final t in all)
        for (final p in t.points) LatLng(p.lat, p.lon),
    ];

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            backgroundColor: AppColors.bg,
            initialCameraFit: CameraFit.bounds(
              bounds: LatLngBounds.fromPoints(allPoints),
              padding: const EdgeInsets.fromLTRB(40, 140, 40, 40),
            ),
            onTap: (_, latLng) => _openNearest(shown, latLng),
          ),
          children: [
            if (online)
              TileLayer(
                urlTemplate: source.urlTemplate,
                subdomains: source.subdomains,
                maxNativeZoom: source.maxZoom,
                maxZoom: source.maxZoom + 2,
                userAgentPackageName: 'com.aawara.aawara_run',
                tileProvider: cache != null
                    ? cache.provider()
                    : NetworkTileProvider(silenceExceptions: true),
                errorTileCallback: (tile, error, stackTrace) {
                  if (!mounted || _tilesFailed) return;
                  setState(() => _tilesFailed = true);
                },
              ),
            PolylineLayer(
              polylines: [
                for (final t in shown)
                  Polyline(
                    points: [for (final p in t.points) LatLng(p.lat, p.lon)],
                    color: AppColors.lime.withValues(alpha: 0.35),
                    strokeWidth: 3,
                  ),
              ],
            ),
          ],
        ),
        // Keeps the header and status bar readable over light map tiles.
        IgnorePointer(
          child: Container(
            key: const Key('heatmap-header-scrim'),
            height: 190,
            decoration: BoxDecoration(
              // Nearly solid behind the header row, then fading out, so
              // the text keeps its contrast on light tiles.
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.55, 1],
                colors: [
                  AppColors.bg.withValues(alpha: 0.95),
                  AppColors.bg.withValues(alpha: 0.9),
                  AppColors.bg.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.md,
              AppSpace.lg,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('YOUR HEATMAP', style: AppText.sectionTitle),
                    const Spacer(),
                    Text(
                      '${shown.length} ${shown.length == 1 ? 'run' : 'runs'}',
                      style: AppText.caption,
                    ),
                    const SizedBox(width: AppSpace.sm),
                    const _RoutesButton(),
                  ],
                ),
                if (!online)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xs),
                    child: Text(
                      'Offline map — routes only',
                      style: AppText.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                if (sports.length > 1) ...[
                  const SizedBox(height: AppSpace.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _chip(
                          'All',
                          _sport == null,
                          () => setState(() => _sport = null),
                        ),
                        for (final s in sports)
                          _chip(
                            s.label,
                            _sport == s,
                            () => setState(() => _sport = s),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpace.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.lime,
        labelStyle: AppText.caption.copyWith(
          color: selected ? AppColors.onLime : AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: AppColors.surfaceRaised,
        side: const BorderSide(color: AppColors.hairline),
        showCheckmark: false,
      ),
    );
  }

  void _openNearest(List<ActivityTrack> tracks, LatLng at) {
    final id = nearestTrackId(tracks, at.latitude, at.longitude);
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ActivityDetailScreen(activityId: id)),
    );
  }
}

class _EmptyHeatmap extends ConsumerWidget {
  const _EmptyHeatmap();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.map_outlined, size: 48, color: AppColors.lime),
              const SizedBox(height: AppSpace.lg),
              Text(
                'Your runs will light up this map',
                style: AppText.title,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                'Every run you record is drawn here. Routes you repeat glow '
                'brighter.',
                style: AppText.body.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpace.xl),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.lime,
                  foregroundColor: AppColors.onLime,
                ),
                onPressed: () => ref.read(selectedTabProvider.notifier).state =
                    AppTab.record,
                child: const Text('Start a run'),
              ),
              const SizedBox(height: AppSpace.md),
              const _RoutesButton(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens saved routes (and the route builder).
class _RoutesButton extends StatelessWidget {
  const _RoutesButton();

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      key: const Key('maps-routes'),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.lime,
        backgroundColor: AppColors.bg.withValues(alpha: 0.7),
      ),
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const RoutesScreen())),
      icon: const Icon(Icons.route_rounded, size: 18),
      label: const Text('Routes'),
    );
  }
}
