import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../share/share_card.dart' show shareCardSize;
import '../share/share_composition.dart';

/// The selected design, big. Over a photo the card can be dragged and
/// pinched; Done returns the placement.
class SharePreviewScreen extends StatefulWidget {
  const SharePreviewScreen({
    super.key,
    required this.build,
    required this.movable,
    this.offset = Offset.zero,
    this.scale = 0.8,
  });

  /// Draws the composition at a given placement.
  final ShareComposition Function(Offset offset, double scale) build;

  /// Whether the sticker sits on a photo and can be moved.
  final bool movable;
  final Offset offset;
  final double scale;

  @override
  State<SharePreviewScreen> createState() => _SharePreviewScreenState();
}

class _SharePreviewScreenState extends State<SharePreviewScreen> {
  late Offset _offset = widget.offset;
  late double _scale = widget.scale;
  double _scaleAtStart = 1;
  Offset? _lastFocal;

  @override
  Widget build(BuildContext context) {
    Widget card = widget.build(_offset, _scale);
    if (widget.movable) {
      card = GestureDetector(
        key: const Key('preview-gestures'),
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
        child: card,
      );
    }
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(widget.movable ? 'Drag and pinch the card' : 'Preview'),
        actions: [
          TextButton(
            key: const Key('preview-done'),
            onPressed: () => Navigator.of(context).pop((_offset, _scale)),
            child: const Text('Done'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: Container(
                foregroundDecoration: BoxDecoration(
                  border: Border.all(color: AppColors.hairline),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: FittedBox(
                    child: SizedBox.fromSize(size: shareCardSize, child: card),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
