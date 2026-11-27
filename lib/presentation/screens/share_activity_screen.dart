import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/export/gpx_exporter.dart';
import '../../data/share/share_service.dart';
import '../../domain/models/share_data.dart';
import '../share/share_card.dart';
import '../share/share_targets.dart';
import '../share/share_template.dart';
import '../widgets/common.dart';

enum _Background { transparent, photo, dark }

/// Pick a card design and background, then send it to Instagram, WhatsApp,
/// the share sheet or the gallery. A photo background turns the card into
/// a sticker you can drag and pinch.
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

class _ShareActivityScreenState extends ConsumerState<ShareActivityScreen> {
  final _captureKey = GlobalKey();
  ShareTemplate? _template;
  _Background _background = _Background.transparent;
  String? _photoPath;
  bool _showAthlete = true;
  bool _busy = false;

  // Sticker placement over a photo, in card coordinates (360×640).
  Offset _offset = Offset.zero;
  double _scale = 1;
  double _scaleAtStart = 1;
  Offset? _lastFocal;

  ShareTemplate _current(List<ShareTemplate> offered) {
    final t = _template ?? widget.initialTemplate;
    return t != null && offered.contains(t) ? t : offered.first;
  }

  Future<void> _pickPhoto() async {
    final path = await ref.read(photoPickerProvider)();
    if (path == null || !mounted) return;
    setState(() {
      _photoPath = path;
      _background = _Background.photo;
      _offset = Offset.zero;
      _scale = 0.8;
    });
  }

  Future<void> _send(ShareTarget target, ShareTemplate template) async {
    setState(() => _busy = true);
    final stem =
        'aawara-${template.name}-'
        '${DateFormat('yyyyMMdd-HHmmss').format(DateTime.now())}';
    await sendCard(
      context,
      ref,
      _captureKey,
      target,
      fileStem: stem,
      sticker: !template.isOpaque && _background == _Background.transparent,
    );
    if (mounted) setState(() => _busy = false);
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
        Uint8List.fromList(gpx.codeUnits),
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
        title: const Text('Share activity'),
      ),
      body: body,
    );
  }

  Widget _body(ShareData data) {
    final offered = ShareTemplate.availableFor(data);
    final template = _current(offered);
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
              child: Center(child: _preview(data, template)),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              children: [
                for (final t in offered)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpace.sm),
                    child: AppChip(
                      key: Key('template-${t.name}'),
                      label: t.label,
                      selected: t == template,
                      onTap: () => setState(() => _template = t),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.sm,
              AppSpace.lg,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppSpace.sm,
                    children: template.isOpaque
                        ? [Text('Full-frame design', style: AppText.caption)]
                        : [
                            AppChip(
                              key: const Key('bg-transparent'),
                              label: 'Clear',
                              selected: _background == _Background.transparent,
                              onTap: () => setState(
                                () => _background = _Background.transparent,
                              ),
                            ),
                            AppChip(
                              key: const Key('bg-photo'),
                              label: 'Photo',
                              icon: Icons.photo_outlined,
                              selected: _background == _Background.photo,
                              onTap: _pickPhoto,
                            ),
                            AppChip(
                              key: const Key('bg-dark'),
                              label: 'Dark',
                              selected: _background == _Background.dark,
                              onTap: () => setState(
                                () => _background = _Background.dark,
                              ),
                            ),
                          ],
                  ),
                ),
                Tooltip(
                  message: 'Show my name and photo',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      Switch(
                        key: const Key('athlete-toggle'),
                        value: _showAthlete,
                        activeThumbColor: AppColors.lime,
                        onChanged: (v) => setState(() => _showAthlete = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.sm,
            ),
            child: ShareTargetsBar(
              busy: _busy,
              onTarget: (t) => _send(t, template),
              onGpx: data.hasTrack ? () => _sendGpx(data) : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview(ShareData data, ShareTemplate template) {
    final card = ShareCard(
      template: template,
      data: data,
      showAthlete: _showAthlete,
      prLabel: widget.pr?.label,
    );
    final photo = _background == _Background.photo && !template.isOpaque
        ? _photoPath
        : null;

    Widget composition;
    if (template.isOpaque) {
      composition = card;
    } else if (photo != null) {
      composition = GestureDetector(
        onScaleStart: (d) {
          _scaleAtStart = _scale;
          _lastFocal = d.localFocalPoint;
        },
        onScaleUpdate: (d) => setState(() {
          final last = _lastFocal ?? d.localFocalPoint;
          _offset += d.localFocalPoint - last;
          _lastFocal = d.localFocalPoint;
          _scale = (_scaleAtStart * d.scale).clamp(0.4, 2.5);
        }),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              File(photo),
              key: const Key('photo-background'),
              fit: BoxFit.cover,
            ),
            Transform.translate(
              offset: _offset,
              child: Transform.scale(scale: _scale, child: card),
            ),
          ],
        ),
      );
    } else if (_background == _Background.dark) {
      composition = ColoredBox(color: AppColors.bg, child: card);
    } else {
      composition = card;
    }

    return AspectRatio(
      aspectRatio: 9 / 16,
      child: Container(
        key: const Key('share-preview-frame'),
        // Keeps the frame visible when the card is as dark as the page.
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: AppColors.hairline),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: FittedBox(
            child: SizedBox.fromSize(
              size: shareCardSize,
              child: Stack(
                children: [
                  // Shows where the image is see-through; not exported.
                  Positioned.fill(
                    child: CustomPaint(painter: CheckerboardPainter()),
                  ),
                  RepaintBoundary(
                    key: _captureKey,
                    child: SizedBox.fromSize(
                      size: shareCardSize,
                      child: ClipRect(child: composition),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
