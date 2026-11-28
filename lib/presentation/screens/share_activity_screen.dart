import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/export/gpx_exporter.dart';
import '../../data/maps/tile_sources.dart';
import '../../data/share/share_service.dart';
import '../../domain/models/activity_photo.dart';
import '../../domain/models/share_data.dart';
import '../share/share_card.dart' show shareCardSize;
import '../share/share_composition.dart';
import '../share/share_map.dart';
import '../share/share_targets.dart';
import '../share/share_template.dart';
import '../widgets/photo_strip.dart';
import 'share_preview_screen.dart';
import '../widgets/weather_icon.dart';

/// Every design that fits the activity, as a grid of live previews. Tap
/// one to pick it, tap it again to see it big; the row at the bottom sends
/// the picked design.
class ShareActivityScreen extends ConsumerStatefulWidget {
  const ShareActivityScreen({
    super.key,
    required this.activityId,
    this.initialTemplate,
    this.pr,
  });

  final String activityId;
  final ShareTemplate? initialTemplate;

  /// The PR the medal template shows (from Best Efforts).
  final SharePr? pr;

  @override
  ConsumerState<ShareActivityScreen> createState() =>
      _ShareActivityScreenState();
}

class _ShareActivityScreenState extends ConsumerState<ShareActivityScreen>
    with SingleTickerProviderStateMixin {
  final _captureKey = GlobalKey();
  ShareTemplate? _template;
  ShareBackground _background = ShareBackground.clear;
  String? _photoPath;
  bool _showAthlete = true;
  bool _showWeather = true;
  bool _busy = false;
  Offset _offset = Offset.zero;
  double _scale = 0.8;

  /// Plays the replay tile while it is the selected design.
  late final AnimationController _replay;

  @override
  void initState() {
    super.initState();
    _replay = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
  }

  @override
  void dispose() {
    _replay.dispose();
    super.dispose();
  }

  ShareTemplate _current(List<ShareTemplate> offered) {
    final t = _template ?? widget.initialTemplate;
    return t != null && offered.contains(t) ? t : offered.first;
  }

  String get _mapSource => _background == ShareBackground.dark
      ? TileSource.esriDark.id
      : TileSource.esriLight.id;

  void _select(ShareTemplate t, ShareTemplate current, ShareData data) {
    if (t == current) {
      _openPreview(t, data);
      return;
    }
    setState(() => _template = t);
    _syncReplay(t);
  }

  void _syncReplay(ShareTemplate t) {
    if (t.isVideo) {
      _replay.repeat();
    } else {
      _replay.stop();
    }
  }

  ShareComposition _composition(
    ShareTemplate t,
    ShareData data, {
    bool preview = false,
    Offset? offset,
    double? scale,
    double replayProgress = 1,
  }) => ShareComposition(
    template: t,
    data: data,
    background: _background,
    photoPath: _photoPath,
    offset: offset ?? _offset,
    scale: scale ?? _scale,
    showAthlete: _showAthlete,
    showWeather: _showWeather,
    prLabel: widget.pr?.label,
    checkerboard: preview,
    photoCacheWidth: preview ? 480 : null,
    replayProgress: replayProgress,
    mapBuilder: (layout) => ShareMapView(
      activityId: data.activityId,
      route: data.route,
      layout: layout,
      sourceId: _mapSource,
    ),
    replayBuilder: (p) =>
        ReplayView(data: data, progress: p, sourceId: _mapSource),
  );

  Future<void> _openPreview(ShareTemplate t, ShareData data) async {
    final movable =
        !t.isOpaque &&
        _background == ShareBackground.photo &&
        _photoPath != null;
    final placed = await Navigator.of(context).push<(Offset, double)>(
      MaterialPageRoute(
        builder: (_) => SharePreviewScreen(
          movable: movable,
          offset: _offset,
          scale: _scale,
          build: (o, s) => _composition(t, data, offset: o, scale: s),
        ),
      ),
    );
    if (placed != null && mounted) {
      setState(() {
        _offset = placed.$1;
        _scale = placed.$2;
      });
    }
  }

  Future<void> _pickBackground(ShareBackground choice) async {
    if (choice != ShareBackground.photo) {
      setState(() => _background = choice);
      return;
    }
    var photos = const <ActivityPhoto>[];
    try {
      photos = await ref
          .read(activityPhotosProvider(widget.activityId).future)
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      // No photo store: the gallery still works.
    }
    if (!mounted) return;
    String? path;
    if (photos.isEmpty) {
      path = await ref.read(photoPickerProvider)();
    } else {
      final picked = await _photoSheet(photos);
      if (picked == _gallery) {
        path = await ref.read(photoPickerProvider)();
      } else {
        path = picked;
      }
    }
    if (path == null || !mounted) return;
    setState(() {
      _photoPath = path;
      _background = ShareBackground.photo;
      _offset = Offset.zero;
      _scale = 0.8;
    });
  }

  static const _gallery = '<gallery>';

  Future<String?> _photoSheet(List<ActivityPhoto> photos) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Photo background', style: AppText.bodyStrong),
              const SizedBox(height: AppSpace.md),
              SizedBox(
                height: 88,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: photos.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpace.sm),
                  itemBuilder: (_, i) => PhotoThumb(
                    key: Key('bg-activity-photo-$i'),
                    path: photos[i].path,
                    size: 88,
                    onTap: () => Navigator.of(context).pop(photos[i].path),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              ListTile(
                key: const Key('bg-gallery'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.of(context).pop(_gallery),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Map designs must not be exported before their tiles arrive.
  Future<void> _waitForMap(ShareTemplate t, ShareData data) async {
    final layout = t.mapLayout;
    if (layout == null) return;
    try {
      await ref
          .read(
            staticMapProvider(
              ShareMapView.keyFor(data.activityId, layout, _mapSource),
            ).future,
          )
          .timeout(const Duration(seconds: 12));
    } on TimeoutException {
      // Send what we have: the drawn map.
    }
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _send(
    ShareTarget target,
    ShareTemplate t,
    ShareData data,
  ) async {
    if (t.isVideo) {
      await _sendVideo(target, data);
      return;
    }
    setState(() => _busy = true);
    await _waitForMap(t, data);
    if (!mounted) return;
    final stem =
        'aawara-${t.name}-'
        '${DateFormat('yyyyMMdd-HHmmss').format(DateTime.now())}';
    await sendCard(
      context,
      ref,
      _captureKey,
      target,
      fileStem: stem,
      sticker: !t.isOpaque && _background == ShareBackground.clear,
    );
    if (mounted) setState(() => _busy = false);
  }

  /// The last exported replay and the map style it used, so a second
  /// target doesn't encode it again.
  (String, String)? _video;
  bool _cancelVideo = false;

  Future<void> _sendVideo(ShareTarget target, ShareData data) async {
    final messenger = ScaffoldMessenger.of(context);
    final cached = _video;
    String? path =
        cached != null &&
            cached.$1 == _mapSource &&
            File(cached.$2).existsSync()
        ? cached.$2
        : null;
    if (path == null) {
      setState(() => _busy = true);
      _cancelVideo = false;
      final progress = ValueNotifier<double>(0);
      final navigator = Navigator.of(context, rootNavigator: true);
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _VideoProgressDialog(
          progress: progress,
          onCancel: () => _cancelVideo = true,
        ),
      );
      try {
        final layout = ShareTemplate.replay.mapLayout!;
        final map = await ref
            .read(
              staticMapProvider(
                ShareMapView.keyFor(data.activityId, layout, _mapSource),
              ).future,
            )
            .timeout(const Duration(seconds: 12), onTimeout: () => null);
        path = await ref
            .read(replayExporterProvider)
            .export(
              data,
              map: map,
              onProgress: (f) => progress.value = f,
              isCancelled: () => _cancelVideo,
            );
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(content: Text("Couldn't make the video: $e")),
        );
      } finally {
        navigator.pop();
        progress.dispose();
        if (mounted) setState(() => _busy = false);
      }
      if (path == null || !mounted) return;
      _video = (_mapSource, path);
    }
    if (!mounted) return;
    await sendFile(context, ref, path, target, mime: 'video/mp4');
  }

  Future<void> _sendGpx(ShareData data) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final track = await ref.read(
        activityTrackProvider(data.activityId).future,
      );
      final gpx = const GpxExporter().export(
        name: data.name,
        startedAt: data.startedAt,
        track: track,
      );
      final service = ref.read(shareServiceProvider);
      final stem = safeFileStem(data.name);
      final path = await service.writeTemp(
        GpxExporter.encode(gpx),
        '$stem.gpx',
      );
      await service.shareSheet(path, mime: 'application/gpx+xml');
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text("Couldn't export: $e")));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(shareDataProvider(widget.activityId));
    final loaded = async.valueOrNull;
    final pr = widget.pr;
    final data = loaded == null || pr == null ? loaded : loaded.withPr(pr);
    final Widget body;
    if (data != null) {
      body = _body(data);
    } else if (async.isLoading) {
      body = const Center(
        child: CircularProgressIndicator(color: AppColors.lime),
      );
    } else {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xxl),
          child: Text(
            async.hasError
                ? "Couldn't load this activity"
                : 'This activity is no longer available',
            textAlign: TextAlign.center,
            style: AppText.body,
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Share'),
        actions: data == null
            ? null
            : [
                IconButton(
                  key: const Key('athlete-toggle'),
                  tooltip: _showAthlete ? 'Hide my name' : 'Show my name',
                  icon: Icon(
                    _showAthlete
                        ? Icons.person_rounded
                        : Icons.person_off_outlined,
                  ),
                  onPressed: () => setState(() => _showAthlete = !_showAthlete),
                ),
                if (data.weather != null)
                  IconButton(
                    key: const Key('weather-toggle'),
                    tooltip: _showWeather
                        ? 'Hide the weather'
                        : 'Show the weather',
                    icon: Icon(
                      _showWeather
                          ? weatherIcon(data.weather!.code)
                          : Icons.cloud_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _showWeather = !_showWeather),
                  ),
                PopupMenuButton<ShareBackground>(
                  key: const Key('share-background'),
                  tooltip: 'Background',
                  icon: const Icon(Icons.wallpaper_rounded),
                  color: AppColors.surface,
                  onSelected: _pickBackground,
                  itemBuilder: (_) => [
                    for (final (bg, key, label) in const [
                      (ShareBackground.clear, 'bg-transparent', 'Clear'),
                      (ShareBackground.dark, 'bg-dark', 'Dark'),
                      (ShareBackground.photo, 'bg-photo', 'Photo…'),
                    ])
                      CheckedPopupMenuItem(
                        key: Key(key),
                        value: bg,
                        checked: _background == bg,
                        child: Text(label),
                      ),
                  ],
                ),
              ],
      ),
      body: body,
    );
  }

  Widget _body(ShareData data) {
    final offered = ShareTemplate.availableFor(data);
    final current = _current(offered);
    if (current.isVideo && !_replay.isAnimating) {
      // Opened with the replay selected: start it after this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_replay.isAnimating) _syncReplay(current);
      });
    }
    return Stack(
      children: [
        // The full-size card that gets exported, hidden behind the grid.
        Positioned(
          left: 0,
          top: 0,
          child: IgnorePointer(
            child: RepaintBoundary(
              key: _captureKey,
              child: SizedBox.fromSize(
                size: shareCardSize,
                child: _composition(current, data),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: ColoredBox(
            color: AppColors.bg,
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: GridView.builder(
                      key: const Key('share-grid'),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.md,
                        AppSpace.sm,
                        AppSpace.md,
                        AppSpace.md,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: AppSpace.md,
                            crossAxisSpacing: AppSpace.md,
                            childAspectRatio: 9 / 16,
                          ),
                      itemCount: offered.length,
                      itemBuilder: (_, i) =>
                          _tile(offered[i], offered[i] == current, data),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppColors.hairline),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.sm,
                      vertical: AppSpace.xs,
                    ),
                    child: ShareTargetsBar(
                      busy: _busy,
                      canCopy: !current.isVideo,
                      onTarget: (t) => _send(t, current, data),
                      onGpx: data.hasTrack ? () => _sendGpx(data) : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tile(ShareTemplate t, bool selected, ShareData data) {
    Widget card(double progress) =>
        _composition(t, data, preview: true, replayProgress: progress);
    return GestureDetector(
      key: Key('share-tile-${t.name}'),
      onTap: () => _select(t, _current(ShareTemplate.availableFor(data)), data),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox.fromSize(
                  size: shareCardSize,
                  child: t.isVideo && selected
                      ? AnimatedBuilder(
                          animation: _replay,
                          builder: (_, _) => card(_replay.value),
                        )
                      : card(1),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: selected ? Colors.white : AppColors.hairline,
                    width: selected ? 3 : 1,
                  ),
                ),
              ),
            ),
          ),
          if (t.isVideo)
            Positioned(
              left: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.play_arrow_rounded,
                      size: 14,
                      color: AppColors.lime,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'Video',
                      style: AppText.caption.copyWith(
                        fontSize: 10.5,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (selected)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                key: const Key('share-selected'),
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Colors.black,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VideoProgressDialog extends StatelessWidget {
  const _VideoProgressDialog({required this.progress, required this.onCancel});

  final ValueNotifier<double> progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Making your replay'),
        content: ValueListenableBuilder<double>(
          valueListenable: progress,
          builder: (_, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: value,
                color: AppColors.lime,
                backgroundColor: AppColors.surfaceHigh,
              ),
              const SizedBox(height: AppSpace.sm),
              Text('${(value * 100).round()}%', style: AppText.caption),
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('video-cancel'),
            onPressed: onCancel,
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
