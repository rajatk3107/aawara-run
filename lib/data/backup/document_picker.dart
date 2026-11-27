import 'package:flutter/services.dart';

/// Android's "Save as" and "Open" pickers (Storage Access Framework), so a
/// backup can go to Downloads, Google Drive or any other provider without
/// the app needing storage permission or an account.
class DocumentPicker {
  const DocumentPicker();

  static const _channel = MethodChannel('aawara/files');

  /// Asks where to save [path] as [name]; false when the user cancels.
  Future<bool> saveAs(
    String path, {
    required String name,
    String mime = 'application/zip',
  }) async {
    final saved = await _channel.invokeMethod<bool>('saveAs', {
      'path': path,
      'name': name,
      'mime': mime,
    });
    return saved ?? false;
  }

  /// Lets the user pick a file and returns a private copy of it, or null
  /// when they cancel.
  Future<String?> open({
    List<String> mimes = const [
      'application/zip',
      'application/x-zip-compressed',
      'application/octet-stream',
    ],
  }) => _channel.invokeMethod<String>('open', {'mimes': mimes});
}
