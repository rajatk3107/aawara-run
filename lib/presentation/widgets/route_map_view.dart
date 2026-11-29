import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_theme.dart';
import '../../data/maps/tile_cache.dart';
import '../../data/maps/tile_sources.dart';
import '../../domain/engines/replay_timeline.dart';
import '../../domain/models/gps_point.dart';
import 'route_map.dart';

/// Route map with online tiles and a graceful offline fallback.
///
/// Behaviour:
///  * **Online** — real basemap tiles (CARTO dark by default) with the route
///    drawn as a glowing polyline, plus start/finish markers.
///  * **Offline** — falls back to [RouteMap], the coordinate-only renderer, so
///    the route is always visible even with no network and no cached tiles.
///
/// The fallback is driven by *actual tile failures*, not just the connectivity
/// hint: a connected network with no internet still degrades correctly.
class RouteMapView extends StatefulWidget {
  const RouteMapView({
    super.key,
    required this.points,
    this.height = 220,
    this.source = TileSource.esriDark,
    this.interactive = true,
    this.borderRadius = AppRadius.lg,
    this.showAttribution = true,
    this.followLatest = false,
    this.padding = const EdgeInsets.all(28),
    this.tileCache,
    this.offline = false,
    this.replayProgress,
    this.guide,
  });

  final List<TrackPoint> points;

  /// A route to follow, drawn faintly under the track and kept in the
  /// first view.
  final List<(double, double)>? guide;
  final double height;
  final TileSource source;
  final bool interactive;
  final double borderRadius;
  final bool showAttribution;

  /// When true the camera re-centres on the newest point (live recording).
  final bool followLatest;
  final EdgeInsets padding;

  /// Persistent tile cache. When null, tiles are fetched without caching.
  final TileCache? tileCache;

  /// Always use the drawn fallback ("Use online maps" is off).
  final bool offline;

  /// 0..1 while replaying: the route is drawn up to this moment with a
  /// marker; null shows the whole route.
  final double? replayProgress;

  @override
  State<RouteMapView> createState() => _RouteMapViewState();
}

class _RouteMapViewState extends State<RouteMapView> {
  final MapController _controller = MapController();
  bool _tilesFailed = false;
  bool _mapReady = false;
  int _lastPointCount = 0;
  ReplayTimeline? _timelineCache;
  List<TrackPoint>? _timelineFor;

  ReplayTimeline get _timeline {
    if (!identical(_timelineFor, widget.points)) {
      _timelineFor = widget.points;
      _timelineCache = ReplayTimeline(widget.points);
    }
    return _timelineCache!;
  }

  @override
  void didUpdateWidget(covariant RouteMapView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // A new tile source means a fresh chance to load tiles.
    if (oldWidget.source.id != widget.source.id) {
      _tilesFailed = false;
    }

    if (widget.points.length != _lastPointCount &&
        widget.points.isNotEmpty &&
        _mapReady) {
      _lastPointCount = widget.points.length;

      if (widget.followLatest) {
        final last = widget.points.last;
        try {
          _controller.move(LatLng(last.lat, last.lon), _controller.camera.zoom);
        } catch (_) {
          // Controller not attached yet.
        }
      } else {
        // `initialCameraFit` only applies on the first build. When the track
        // arrives asynchronously (or grows), the camera must be refitted or
        // the route renders as a dot at world zoom.
        _fitToTrack();
      }
    }
  }

  List<LatLng> get _latLngs =>
      widget.points.map((p) => LatLng(p.lat, p.lon)).toList();

  List<LatLng> get _guideLatLngs => [
    for (final (lat, lon) in widget.guide ?? const <(double, double)>[])
      LatLng(lat, lon),
  ];

  bool get _hasGuide => (widget.guide?.length ?? 0) >= 2;

  /// What the camera fits: the track and the route being followed.
  List<LatLng> get _fitCoords => [..._latLngs, if (_hasGuide) ..._guideLatLngs];

  /// Fits the camera to the current track.
  ///
  /// Deferred to after the frame: `fitCamera` needs the map's laid-out size,
  /// and calling it from `onMapReady` (before layout) yields a world-zoom fit.
  void _fitToTrack() {
    if (widget.points.length < 2 && !_hasGuide) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || (widget.points.length < 2 && !_hasGuide)) return;
      try {
        _controller.fitCamera(
          CameraFit.coordinates(
            coordinates: _fitCoords,
            padding: widget.padding,
            maxZoom: 17,
          ),
        );
      } catch (_) {
        // Controller not attached yet.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if ((widget.points.length < 2 && !_hasGuide) ||
        _tilesFailed ||
        widget.offline) {
      return _OfflineFallback(
        points: widget.points,
        guide: widget.guide,
        height: widget.height,
        borderRadius: widget.borderRadius,
        showOfflineBadge:
            _tilesFailed && !widget.offline && widget.points.length >= 2,
      );
    }

    final coords = _latLngs;
    final overlay = MapOverlayColors.forSource(widget.source);
    final progress = widget.replayProgress;
    final frame = progress == null ? null : _timeline.at(progress);
    final drawn = frame == null
        ? coords
        : [...coords.take(frame.index + 1), LatLng(frame.lat, frame.lon)];

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCameraFit: CameraFit.coordinates(
                  coordinates: _fitCoords,
                  padding: widget.padding,
                  maxZoom: 17,
                ),
                backgroundColor: AppColors.bg,
                interactionOptions: InteractionOptions(
                  flags: widget.interactive
                      ? InteractiveFlag.all & ~InteractiveFlag.rotate
                      : InteractiveFlag.none,
                ),
                onMapReady: () {
                  _mapReady = true;
                  _lastPointCount = widget.points.length;
                  // The first build may have had no points; fit now that the
                  // map is attached.
                  _fitToTrack();
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: widget.source.urlTemplate,
                  subdomains: widget.source.subdomains,
                  maxNativeZoom: widget.source.maxZoom,
                  maxZoom: widget.source.maxZoom + 2,
                  userAgentPackageName: 'com.aawara.aawara_run',
                  tileProvider: widget.tileCache != null
                      ? widget.tileCache!.provider()
                      : NetworkTileProvider(silenceExceptions: true),
                  tileBuilder: widget.source.baseFilter == null
                      ? null
                      : (context, tile, _) => ColorFiltered(
                          colorFilter: ColorFilter.matrix(
                            widget.source.baseFilter!,
                          ),
                          child: tile,
                        ),
                  errorTileCallback: (tile, error, stackTrace) {
                    if (!mounted || _tilesFailed) return;
                    // One failed tile is enough to know the network is not
                    // usable; switch to the offline renderer immediately.
                    setState(() => _tilesFailed = true);
                  },
                ),
                if (widget.source.labelsUrlTemplate != null)
                  TileLayer(
                    urlTemplate: widget.source.labelsUrlTemplate,
                    maxNativeZoom: widget.source.maxZoom,
                    maxZoom: widget.source.maxZoom + 2,
                    userAgentPackageName: 'com.aawara.aawara_run',
                    tileProvider: widget.tileCache != null
                        ? widget.tileCache!.provider()
                        : NetworkTileProvider(silenceExceptions: true),
                  ),
                PolylineLayer(
                  polylines: [
                    if (_hasGuide)
                      Polyline(
                        points: _guideLatLngs,
                        strokeWidth: 7,
                        color: Colors.white.withValues(alpha: 0.35),
                        strokeCap: StrokeCap.round,
                        strokeJoin: StrokeJoin.round,
                      ),
                    // In a replay the whole route stays faint underneath.
                    if (frame != null)
                      Polyline(
                        points: coords,
                        strokeWidth: 3.4,
                        color: overlay.route.withValues(alpha: 0.3),
                        strokeCap: StrokeCap.round,
                        strokeJoin: StrokeJoin.round,
                      ),
                    // Glow pass.
                    if (drawn.length >= 2)
                      Polyline(
                        points: drawn,
                        strokeWidth: 9,
                        color: overlay.routeGlow,
                        strokeCap: StrokeCap.round,
                        strokeJoin: StrokeJoin.round,
                      ),
                    // Core line.
                    if (drawn.length >= 2)
                      Polyline(
                        points: drawn,
                        strokeWidth: 3.4,
                        color: overlay.route,
                        strokeCap: StrokeCap.round,
                        strokeJoin: StrokeJoin.round,
                      ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    if (coords.isNotEmpty)
                      Marker(
                        point: coords.first,
                        width: 18,
                        height: 18,
                        child: _Dot(color: overlay.start, filled: true),
                      ),
                    if (frame == null && coords.isNotEmpty)
                      Marker(
                        point: coords.last,
                        width: 18,
                        height: 18,
                        child: _Dot(color: overlay.finish, filled: false),
                      ),
                    if (frame != null)
                      Marker(
                        point: LatLng(frame.lat, frame.lon),
                        width: 22,
                        height: 22,
                        child: Container(
                          key: const Key('replay-marker'),
                          decoration: BoxDecoration(
                            color: overlay.route,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: overlay.route.withValues(alpha: 0.6),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                // The tile licence needs the credit, but it must never
                // overflow a small preview: one line that ellipsizes.
                if (widget.showAttribution)
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Container(
                      key: const Key('map-attribution'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      color: Colors.black.withValues(alpha: 0.45),
                      child: Text(
                        widget.source.attribution,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 8,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            // Subtle vignette so the lime route reads against busy tiles.
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.1,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.28),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: filled ? color : AppColors.bg,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.4),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.5),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

/// Coordinate-only renderer used when tiles are unavailable.
class _OfflineFallback extends StatelessWidget {
  const _OfflineFallback({
    required this.points,
    this.guide,
    required this.height,
    required this.borderRadius,
    required this.showOfflineBadge,
  });

  final List<TrackPoint> points;
  final List<(double, double)>? guide;
  final double height;
  final double borderRadius;
  final bool showOfflineBadge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RouteMap(
          points: points,
          guide: guide,
          height: height,
          borderRadius: borderRadius,
          strokeWidth: 2.6,
          padding: 22,
        ),
        if (showOfflineBadge)
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 10,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'OFFLINE MAP',
                    style: AppText.label.copyWith(
                      fontSize: 8,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
