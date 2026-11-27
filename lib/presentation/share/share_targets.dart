import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/share/share_service.dart';
import 'card_capture.dart';

enum ShareTarget { instagram, whatsapp, more, save }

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
  final service = ref.read(shareServiceProvider);
  try {
    final bytes = await capturePng(key);
    final name = '$fileStem.png';
    final path = await service.writeTemp(bytes, name);
    final outcome = await switch (target) {
      ShareTarget.instagram => service.instagramStory(path, sticker: sticker),
      ShareTarget.whatsapp => service.whatsApp(path),
      ShareTarget.more => service.shareSheet(path),
      ShareTarget.save => service.saveToGallery(path, name: name),
    };
    if (outcome == ShareOutcome.saved) {
      messenger.showSnackBar(const SnackBar(content: Text('Saved to Photos')));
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
  });

  final void Function(ShareTarget target) onTarget;
  final VoidCallback? onGpx;
  final bool busy;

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
          'target-more',
          Icons.ios_share_rounded,
          'More',
          () => onTarget(ShareTarget.more),
        ),
        button(
          'target-save',
          Icons.download_rounded,
          'Save',
          () => onTarget(ShareTarget.save),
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
