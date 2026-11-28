import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/share_data.dart';
import 'share_card.dart';
import 'share_targets.dart';
import 'share_template.dart';

/// What sits behind a sticker design.
enum ShareBackground { clear, dark, photo }

/// A design with its background, at 360×640. The same widget draws the
/// grid tiles, the big preview and the hidden card that gets exported, so
/// what you pick is exactly what is sent.
class ShareComposition extends StatelessWidget {
  const ShareComposition({
    super.key,
    required this.template,
    required this.data,
    this.background = ShareBackground.clear,
    this.photoPath,
    this.offset = Offset.zero,
    this.scale = 0.8,
    this.showAthlete = true,
    this.showWeather = true,
    this.prLabel,
    this.mapBuilder,
    this.replayBuilder,
    this.replayProgress = 1,
    this.checkerboard = false,
    this.photoCacheWidth,
  });

  final ShareTemplate template;
  final ShareData data;
  final ShareBackground background;
  final String? photoPath;

  /// Sticker placement over a photo, in card coordinates.
  final Offset offset;
  final double scale;
  final bool showAthlete;
  final bool showWeather;
  final String? prLabel;
  final Widget Function(MapLayout layout)? mapBuilder;
  final Widget Function(double progress)? replayBuilder;
  final double replayProgress;

  /// Show where a sticker is see-through (previews only, never exported).
  final bool checkerboard;

  /// Decode the photo smaller in grid tiles.
  final int? photoCacheWidth;

  bool get _photo =>
      !template.isOpaque &&
      background == ShareBackground.photo &&
      photoPath != null;

  @override
  Widget build(BuildContext context) {
    final card = ShareCard(
      template: template,
      data: data,
      showAthlete: showAthlete,
      showWeather: showWeather,
      prLabel: prLabel,
      mapBuilder: mapBuilder,
      replayBuilder: replayBuilder,
      replayProgress: replayProgress,
    );
    final Widget composition;
    if (template.isOpaque) {
      composition = card;
    } else if (_photo) {
      composition = Stack(
        fit: StackFit.expand,
        children: [
          Image.file(
            File(photoPath!),
            key: const Key('photo-background'),
            fit: BoxFit.cover,
            cacheWidth: photoCacheWidth,
            errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.bg),
          ),
          Transform.translate(
            offset: offset,
            child: Transform.scale(scale: scale, child: card),
          ),
        ],
      );
    } else if (background == ShareBackground.dark) {
      composition = ColoredBox(color: AppColors.bg, child: card);
    } else {
      composition = card;
    }
    return SizedBox.fromSize(
      size: shareCardSize,
      child: Stack(
        children: [
          if (checkerboard &&
              !template.isOpaque &&
              !_photo &&
              background == ShareBackground.clear)
            Positioned.fill(child: CustomPaint(painter: CheckerboardPainter())),
          Positioned.fill(child: ClipRect(child: composition)),
        ],
      ),
    );
  }
}
