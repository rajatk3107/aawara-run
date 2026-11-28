import 'package:flutter/services.dart';

/// Turns raw RGBA frames into an H.264 MP4.
abstract class VideoEncoder {
  Future<void> start(
    String path, {
    required int width,
    required int height,
    required int fps,
    int bitrate = 6000000,
  });

  /// One frame: width × height × 4 bytes, RGBA.
  Future<void> addFrame(Uint8List rgba);

  /// Writes the end of the file.
  Future<void> finish();

  /// Stops and frees the encoder; the file is left for the caller to delete.
  Future<void> cancel();
}

/// Android `MediaCodec` + `MediaMuxer` behind the `aawara/video` channel.
class AndroidVideoEncoder implements VideoEncoder {
  const AndroidVideoEncoder();

  static const _channel = MethodChannel('aawara/video');

  @override
  Future<void> start(
    String path, {
    required int width,
    required int height,
    required int fps,
    int bitrate = 6000000,
  }) => _channel.invokeMethod('start', {
    'path': path,
    'width': width,
    'height': height,
    'fps': fps,
    'bitrate': bitrate,
  });

  @override
  Future<void> addFrame(Uint8List rgba) =>
      _channel.invokeMethod('frame', {'rgba': rgba});

  @override
  Future<void> finish() => _channel.invokeMethod('finish');

  @override
  Future<void> cancel() async {
    try {
      await _channel.invokeMethod('cancel');
    } on PlatformException {
      // Already released.
    }
  }
}
