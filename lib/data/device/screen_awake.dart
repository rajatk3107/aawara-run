import 'package:flutter/services.dart';

/// Keeps the screen from sleeping (Android `FLAG_KEEP_SCREEN_ON`). Only
/// affects this app's window, so it ends when the app is closed.
class ScreenAwake {
  const ScreenAwake();

  static const _channel = MethodChannel('aawara/screen');

  Future<void> set(bool on) async {
    try {
      await _channel.invokeMethod<void>('keepOn', {'on': on});
    } on MissingPluginException {
      // Not on Android (tests, desktop): nothing to do.
    } on PlatformException {
      // Never let screen handling break a recording.
    }
  }
}
