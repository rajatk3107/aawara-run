import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Share cards are laid out at 360×640 and exported at 1080×1920.
const double shareCardPixelRatio = 3;

/// Renders the [RepaintBoundary] behind [key] at export resolution.
Future<ui.Image> captureCardImage(
  GlobalKey key, {
  double pixelRatio = shareCardPixelRatio,
}) {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return boundary.toImage(pixelRatio: pixelRatio);
}

/// The [RepaintBoundary] behind [key] as PNG bytes.
Future<Uint8List> capturePng(
  GlobalKey key, {
  double pixelRatio = shareCardPixelRatio,
}) async {
  final image = await captureCardImage(key, pixelRatio: pixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
