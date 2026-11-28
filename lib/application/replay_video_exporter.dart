import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:intl/intl.dart';

import '../data/maps/static_map.dart';
import '../data/share/video_encoder.dart';
import '../domain/models/share_data.dart';
import '../presentation/share/replay_frame_painter.dart';

/// Paints the route replay frame by frame and encodes it to an MP4 in the
/// share folder.
class ReplayVideoExporter {
  ReplayVideoExporter({
    required this.encoder,
    required this.tempDir,
    this.width = 720,
    this.height = 1280,
    this.fps = 30,
    this.motion = const Duration(seconds: 8),
    this.hold = const Duration(milliseconds: 1500),
  });

  final VideoEncoder encoder;
  final Future<Directory> Function() tempDir;
  final int width;
  final int height;
  final int fps;

  /// How long the route takes to draw.
  final Duration motion;

  /// How long the finished route stays on screen.
  final Duration hold;

  int get _motionFrames => (fps * motion.inMilliseconds / 1000).round();
  int get frameCount => (fps * (motion + hold).inMilliseconds / 1000).round();

  /// The MP4's path, or null when [isCancelled] stopped it.
  Future<String?> export(
    ShareData data, {
    StaticMap? map,
    void Function(double fraction)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final dir = Directory('${(await tempDir()).path}/share');
    await dir.create(recursive: true);
    final stamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
    final path = '${dir.path}/aawara-replay-$stamp.mp4';
    await encoder.start(path, width: width, height: height, fps: fps);
    try {
      for (var i = 0; i < frameCount; i++) {
        if (isCancelled?.call() ?? false) {
          await _abandon(path);
          return null;
        }
        final p = i >= _motionFrames - 1 ? 1.0 : i / (_motionFrames - 1);
        await encoder.addFrame(await _frame(data, map, p));
        onProgress?.call((i + 1) / frameCount);
      }
      await encoder.finish();
      return path;
    } catch (_) {
      await _abandon(path);
      rethrow;
    }
  }

  Future<void> _abandon(String path) async {
    await encoder.cancel();
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  Future<Uint8List> _frame(ShareData data, StaticMap? map, double p) async {
    final recorder = ui.PictureRecorder();
    ReplayFramePainter(
      data: data,
      progress: p,
      map: map,
    ).paint(Canvas(recorder), Size(width.toDouble(), height.toDouble()));
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }
}
