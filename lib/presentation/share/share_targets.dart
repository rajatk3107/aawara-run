import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/share/share_service.dart';
import 'card_capture.dart';

enum ShareTarget { instagram, whatsapp, more, save, copy }

/// Captures the card behind [key] at 1080×1920 and sends it to [target].
/// [sticker] marks a transparent card for Instagram's sticker mode.
Future<void> sendCard(
  BuildContext context,
  WidgetRef ref,
  GlobalKey key,
  ShareTarget target, {
  required String fileStem,
  bool sticker = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final bytes = await capturePng(key);
    final path = await ref
        .read(shareServiceProvider)
        .writeTemp(bytes, '$fileStem.png');
    if (!context.mounted) return;
    await sendFile(context, ref, path, target, sticker: sticker);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text("Couldn't share: $e")));
  }
}

/// Sends an exported file (PNG or MP4) to [target] and confirms saves and
/// copies.
Future<void> sendFile(
  BuildContext context,
  WidgetRef ref,
  String path,
  ShareTarget target, {
  String mime = 'image/png',
  bool sticker = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final service = ref.read(shareServiceProvider);
  final name = path.split('/').last;
  try {
    final outcome = await switch (target) {
      ShareTarget.instagram => service.instagramStory(
        path,
        sticker: sticker,
        mime: mime,
      ),
      ShareTarget.whatsapp => service.whatsApp(path, mime: mime),
      ShareTarget.more => service.shareSheet(path, mime: mime),
      ShareTarget.save => service.saveToGallery(path, name: name, mime: mime),
      ShareTarget.copy => service.copyImage(path),
    };
    final text = switch (outcome) {
      ShareOutcome.saved =>
        mime.startsWith('video/') ? 'Saved to Videos' : 'Saved to Photos',
      ShareOutcome.copied => 'Copied — paste it anywhere',
      _ => null,
    };
    if (text != null) {
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text("Couldn't share: $e")));
  }
}

/// The row of share destinations under a card preview.
class ShareTargetsBar extends StatelessWidget {
  const ShareTargetsBar({
    super.key,
    required this.onTarget,
    this.onGpx,
    this.busy = false,
    this.canCopy = true,
  });

  final void Function(ShareTarget target) onTarget;
  final VoidCallback? onGpx;
  final bool busy;

  /// Images can be copied; videos can't.
  final bool canCopy;

  @override
  Widget build(BuildContext context) {
    Widget button(
      String key,
      IconData icon,
      String label,
      VoidCallback onTap,
    ) => Expanded(
      child: InkWell(
        key: Key(key),
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: busy ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceHigh,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: busy ? AppColors.textTertiary : AppColors.lime,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: AppText.caption),
              ),
            ],
          ),
        ),
      ),
    );
    return Row(
      children: [
        button(
          'target-instagram',
          Icons.amp_stories_rounded,
          'Story',
          () => onTarget(ShareTarget.instagram),
        ),
        button(
          'target-whatsapp',
          Icons.chat_rounded,
          'WhatsApp',
          () => onTarget(ShareTarget.whatsapp),
        ),
        button(
          'target-save',
          Icons.download_rounded,
          'Save',
          () => onTarget(ShareTarget.save),
        ),
        if (canCopy)
          button(
            'target-copy',
            Icons.copy_rounded,
            'Copy',
            () => onTarget(ShareTarget.copy),
          ),
        button(
          'target-more',
          Icons.ios_share_rounded,
          'More',
          () => onTarget(ShareTarget.more),
        ),
        if (onGpx != null)
          button('target-gpx', Icons.route_rounded, 'GPX', onGpx!),
      ],
    );
  }
}

/// A grey-and-white checkerboard that marks transparent areas in a preview.
class CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cell = 12.0;
    final a = Paint()..color = const Color(0xFF2A2C35);
    final b = Paint()..color = const Color(0xFF1F2128);
    for (var y = 0.0; y < size.height; y += cell) {
      for (var x = 0.0; x < size.width; x += cell) {
        final odd = ((x ~/ cell) + (y ~/ cell)).isOdd;
        canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), odd ? a : b);
      }
    }
  }

  @override
  bool shouldRepaint(CheckerboardPainter old) => false;
}
