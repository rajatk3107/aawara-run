import 'dart:async';

import 'package:flutter/services.dart';

/// Files opened with, or shared to, the app (GPX/FIT/TCX), already copied
/// into the cache by MainActivity.
class IncomingFiles {
  IncomingFiles() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'file' && call.arguments is String) {
        _files.add(call.arguments as String);
      }
    });
  }

  static const _channel = MethodChannel('aawara/incoming');
  final _files = StreamController<String>.broadcast();

  /// Files that arrive while the app is running.
  Stream<String> get files => _files.stream;

  /// The file the app was opened with, if any (once).
  Future<String?> take() async {
    try {
      return await _channel.invokeMethod<String>('take');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
