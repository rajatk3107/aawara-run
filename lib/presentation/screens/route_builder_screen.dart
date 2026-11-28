import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../application/providers.dart';
import '../../application/route_draft.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/maps/tile_sources.dart';
import '../../domain/models/saved_route.dart';
import '../widgets/common.dart';

/// Where the most recent activity started, so the builder opens nearby.
final lastStartProvider = FutureProvider.autoDispose<(double, double)?>(
  (ref) => ref.watch(activityRepositoryProvider).lastStartPoint(),
);

/// Draw a route by tapping the map. Pops with the saved route.
class RouteBuilderScreen extends ConsumerStatefulWidget {
  const RouteBuilderScreen({super.key});

  @override
  ConsumerState<RouteBuilderScreen> createState() => _RouteBuilderScreenState();
}

class _RouteBuilderScreenState extends ConsumerState<RouteBuilderScreen> {
  late final RouteDraft _draft = RouteDraft(
    ref.read(roadRouterProvider),
    ref.read(elevationServiceProvider),
  );
  bool _toldFallback = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _draft.addListener(_changed);
  }

  @override
  void dispose() {
    _draft.removeListener(_changed);
    _draft.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    if (_draft.fellBack && !_toldFallback) {
      _toldFallback = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No connection — drawing straight lines')),
      );
    }
    setState(() {});
  }

  Future<void> _save() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(),
    );
    if (name == null || !mounted) return;
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final route = await ref
        .read(routeRepositoryProvider)
        .create(name, _draft.points, gain: _draft.gain);
    ref.invalidate(routesProvider);
    if (mounted) navigator.pop<SavedRoute>(route);
  }

  @override
  Widget build(BuildContext context) {
    final start = ref.watch(lastStartProvider);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('New route'),
        actions: [
          IconButton(
            key: const Key('builder-undo'),
            tooltip: 'Undo',
            icon: const Icon(Icons.undo_rounded),
            onPressed: _draft.waypoints.isEmpty ? null : _draft.undo,
          ),
          IconButton(
            key: const Key('builder-clear'),
            tooltip: 'Clear',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _draft.waypoints.isEmpty ? null : _draft.clear,
          ),
        ],
      ),
      body: start.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.lime),
        ),
        error: (_, _) => _body(null),
        data: _body,
      ),
    );
  }

  Widget _body((double, double)? start) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final source = TileSource.forStyle(settings?.mapStyle ?? MapStyle.dark);
    final online = settings?.useOnlineMaps ?? true;
    final cache = ref.watch(tileCacheProvider).valueOrNull;
    final overlay = MapOverlayColors.forSource(source);
    final useMiles = settings?.useMiles ?? false;
    final line = [for (final (lat, lon) in _draft.points) LatLng(lat, lon)];

    return Column(
      children: [
        Expanded(
          child: FlutterMap(
            key: const Key('builder-map'),
            options: MapOptions(
              backgroundColor: AppColors.bg,
              initialCenter: start == null
                  ? const LatLng(20, 0)
                  : LatLng(start.$1, start.$2),
              initialZoom: start == null ? 3 : 15,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: (_, p) => _draft.add((p.latitude, p.longitude)),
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
                ),
              if (line.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: line,
                      strokeWidth: 8,
                      color: overlay.routeGlow,
                    ),
                    Polyline(
                      points: line,
                      strokeWidth: 3.6,
                      color: overlay.route,
                      strokeCap: StrokeCap.round,
                      strokeJoin: StrokeJoin.round,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (final (i, (lat, lon)) in _draft.waypoints.indexed)
                    Marker(
                      point: LatLng(lat, lon),
                      width: 14,
                      height: 14,
                      child: Container(
                        decoration: BoxDecoration(
                          color: i == 0 ? AppColors.lime : AppColors.bg,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.lime, width: 2.5),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        _Panel(
          draft: _draft,
          useMiles: useMiles,
          saving: _saving,
          onSnap: (v) => _draft.snap = v,
          onSave: _save,
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.draft,
    required this.useMiles,
    required this.saving,
    required this.onSnap,
    required this.onSave,
  });

  final RouteDraft draft;
  final bool useMiles;
  final bool saving;
  final ValueChanged<bool> onSnap;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final gain = draft.gain;
    Widget stat(Key key, String label, String value, String unit) => Expanded(
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.label),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value, style: AppText.metric(size: 24)),
                const SizedBox(width: 3),
                Text(unit, style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.md + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              stat(
                const Key('builder-distance'),
                'DISTANCE',
                Fmt.distance(draft.meters, useMiles: useMiles),
                Fmt.unitLabelLower(useMiles: useMiles),
              ),
              stat(
                const Key('builder-gain'),
                'CLIMB',
                draft.loadingHeights
                    ? '…'
                    : gain == null
                    ? '—'
                    : '+${Fmt.elevation(gain)}',
                'm',
              ),
              Column(
                key: const Key('builder-snap'),
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('FOLLOW ROADS', style: AppText.label),
                  Switch.adaptive(
                    value: draft.snap,
                    onChanged: onSnap,
                    activeThumbColor: AppColors.onLime,
                    activeTrackColor: AppColors.lime,
                    inactiveThumbColor: AppColors.textTertiary,
                    inactiveTrackColor: AppColors.surfaceHigh,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            draft.waypoints.isEmpty
                ? 'Tap the map to start your route'
                : draft.busy
                ? 'Finding the way…'
                : 'Tap to add the next point',
            style: AppText.caption,
          ),
          const SizedBox(height: AppSpace.md),
          LimeButton(
            key: const Key('builder-save'),
            label: saving ? 'Saving…' : 'Save route',
            icon: Icons.bookmark_add_outlined,
            onPressed: draft.canSave && !saving ? onSave : null,
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    Navigator.of(context).pop(name.isEmpty ? 'My route' : name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: const Text('Name this route'),
      content: TextField(
        key: const Key('route-name'),
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'e.g. Lake loop'),
        onSubmitted: (_) => _done(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('route-name-save'),
          onPressed: _done,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
