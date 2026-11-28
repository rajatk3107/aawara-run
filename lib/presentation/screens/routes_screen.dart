import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/export/gpx_exporter.dart';
import '../../data/maps/tile_sources.dart';
import '../../data/share/share_service.dart';
import '../../domain/engines/route_privacy.dart';
import '../../domain/models/gps_point.dart';
import '../../domain/models/saved_route.dart';
import '../app_shell.dart';
import '../app_tabs.dart';
import '../widgets/common.dart';
import '../widgets/route_map.dart';
import '../widgets/route_map_view.dart';
import '../widgets/route_name_dialog.dart';
import 'route_builder_screen.dart';

/// One saved route by id (null once deleted).
final routeProvider = FutureProvider.autoDispose.family<SavedRoute?, String>((
  ref,
  id,
) {
  ref.watch(routesProvider);
  return ref.watch(routeRepositoryProvider).byId(id);
});

/// A route's points as an untimed track, for the map widgets.
List<TrackPoint> routeTrack(List<RoutePoint> points) {
  final epoch = DateTime.utc(2000);
  return [
    for (final (lat, lon) in points)
      TrackPoint(
        point: GpsPoint(lat: lat, lon: lon, timestamp: epoch),
        cumulativeMeters: 0,
        elapsed: Duration.zero,
        moving: Duration.zero,
      ),
  ];
}

String _gainText(double? gain) =>
    gain == null ? '—' : '+${Fmt.elevation(gain)} m';

/// Saved routes, newest first, with a way to draw a new one.
class RoutesScreen extends ConsumerWidget {
  const RoutesScreen({super.key});

  Future<void> _draw(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => const RouteBuilderScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(routesProvider);
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Routes'),
        actions: [
          IconButton(
            key: const Key('route-new'),
            tooltip: 'Draw a route',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _draw(context),
          ),
        ],
      ),
      body: routes.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.lime),
        ),
        error: (e, _) => Center(child: Text('$e', style: AppText.caption)),
        data: (all) => all.isEmpty
            ? _Empty(onDraw: () => _draw(context))
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpace.lg),
                itemCount: all.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
                itemBuilder: (context, i) {
                  final r = all[i];
                  return AppCard(
                    key: Key('route-${r.id}'),
                    padding: const EdgeInsets.all(AppSpace.md),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RouteScreen(routeId: r.id),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 72,
                          height: 56,
                          child: RouteMap(
                            points: routeTrack(r.points),
                            height: 56,
                            strokeWidth: 2,
                            padding: 6,
                            borderRadius: AppRadius.sm,
                          ),
                        ),
                        const SizedBox(width: AppSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.name,
                                style: AppText.bodyStrong,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${Fmt.distance(r.meters, useMiles: useMiles)} '
                                '${Fmt.unitLabelLower(useMiles: useMiles)}'
                                ' · ${_gainText(r.gain)}',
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
                  );
                },
              ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onDraw});

  final VoidCallback onDraw;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.route_rounded, size: 48, color: AppColors.lime),
            const SizedBox(height: AppSpace.lg),
            Text(
              'No routes yet',
              style: AppText.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              'Draw one on the map, or save any activity as a route from its '
              'page. Then follow it while you record.',
              style: AppText.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.xl),
            LimeButton(
              key: const Key('route-draw'),
              label: 'Draw a route',
              icon: Icons.edit_location_alt_outlined,
              onPressed: onDraw,
            ),
          ],
        ),
      ),
    );
  }
}

/// One route: its map, distance and climb, and what you can do with it.
class RouteScreen extends ConsumerStatefulWidget {
  const RouteScreen({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends ConsumerState<RouteScreen> {
  bool _confirmDelete = false;
  bool _busy = false;

  Future<void> _rename(SavedRoute r) async {
    final name = await askRouteName(context, initial: r.name);
    if (name == null) return;
    await ref.read(routeRepositoryProvider).rename(r.id, name);
    ref.invalidate(routesProvider);
  }

  Future<void> _delete(SavedRoute r) async {
    final navigator = Navigator.of(context);
    await ref.read(routeRepositoryProvider).delete(r.id);
    ref.invalidate(routesProvider);
    if (mounted) navigator.pop();
  }

  Future<void> _share(SavedRoute r) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final gpx = const GpxExporter().exportRoute(
        name: r.name,
        points: r.points,
        elevations: r.elevations,
      );
      final service = ref.read(shareServiceProvider);
      final path = await service.writeTemp(
        GpxExporter.encode(gpx),
        '${safeFileStem(r.name)}.gpx',
      );
      await service.shareSheet(path, mime: 'application/gpx+xml');
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text("Couldn't export: $e")));
    }
    if (mounted) setState(() => _busy = false);
  }

  void _run(SavedRoute r) {
    ref.read(pendingRouteProvider.notifier).state = r;
    ref.read(selectedTabProvider.notifier).state = AppTab.record;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final route = ref.watch(routeProvider(widget.routeId));
    final r = route.valueOrNull;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(r?.name ?? 'Route'),
        actions: [
          if (r != null)
            IconButton(
              key: const Key('route-rename'),
              tooltip: 'Rename',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _rename(r),
            ),
        ],
      ),
      body: route.isLoading && r == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.lime),
            )
          : r == null
          ? Center(
              child: Text(
                'This route is no longer available',
                style: AppText.caption,
              ),
            )
          : _body(r),
    );
  }

  Widget _body(SavedRoute r) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final useMiles = settings?.useMiles ?? false;
    final source = TileSource.forStyle(settings?.mapStyle ?? MapStyle.dark);
    Widget stat(Key key, String label, String value) => Expanded(
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.label),
          const SizedBox(height: 2),
          Text(value, style: AppText.metric(size: 26)),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        RouteMapView(
          points: routeTrack(r.points),
          height: 300,
          source: source,
          offline: !(settings?.useOnlineMaps ?? true),
          tileCache: ref.watch(tileCacheProvider).valueOrNull,
        ),
        const SizedBox(height: AppSpace.lg),
        Row(
          children: [
            stat(
              const Key('route-distance'),
              'DISTANCE',
              '${Fmt.distance(r.meters, useMiles: useMiles)} '
                  '${Fmt.unitLabelLower(useMiles: useMiles)}',
            ),
            stat(const Key('route-gain'), 'CLIMB', _gainText(r.gain)),
          ],
        ),
        const SizedBox(height: AppSpace.xl),
        LimeButton(
          key: const Key('route-run'),
          label: 'Run this route',
          icon: Icons.play_arrow_rounded,
          onPressed: () => _run(r),
        ),
        const SizedBox(height: AppSpace.md),
        GhostButton(
          key: const Key('route-share'),
          label: _busy ? 'Exporting…' : 'Share GPX',
          icon: Icons.ios_share_rounded,
          onPressed: _busy ? null : () => _share(r),
        ),
        const SizedBox(height: AppSpace.md),
        if (!_confirmDelete)
          GhostButton(
            key: const Key('route-delete'),
            label: 'Delete route',
            icon: Icons.delete_outline_rounded,
            color: AppColors.danger,
            onPressed: () => setState(() => _confirmDelete = true),
          )
        else
          GhostButton(
            key: const Key('route-delete-confirm'),
            label: 'Tap again to delete',
            icon: Icons.delete_forever_rounded,
            color: AppColors.danger,
            onPressed: () => _delete(r),
          ),
      ],
    );
  }
}
