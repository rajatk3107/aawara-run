import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/config/share_config.dart' as config;

/// What happened when the user picked a share target.
enum ShareOutcome {
  /// The target app opened with the image.
  opened,

  /// The system share sheet was shown (directly or as a fallback).
  sheet,

  /// The image was saved to the gallery.
  saved,

  /// The image was put on the clipboard.
  copied,
}

/// A file name stem from free text: letters and digits of any script are
/// kept, everything else becomes "-"; falls back to "activity".
String safeFileStem(String name) {
  final stem = name
      .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return stem.isEmpty ? 'activity' : stem;
}

typedef SheetSharer =
    Future<void> Function(String path, {String? text, String mime});

Future<void> _systemSheet(
  String path, {
  String? text,
  String mime = 'image/png',
}) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(path, mimeType: mime)],
      text: text,
    ),
  );
}

/// Sends exported files to Instagram, WhatsApp, the gallery or the share
/// sheet. Android targets go through the `aawara/share` channel in
/// MainActivity; when a target app is missing, or on a platform without
/// the channel, it falls back to the share sheet.
class ShareService {
  ShareService({
    SheetSharer? sheet,
    Future<Directory> Function()? tempDir,
    this.facebookAppId = config.facebookAppId,
  }) : _sheet = sheet ?? _systemSheet,
       _tempDir = tempDir ?? getTemporaryDirectory;

  static const _channel = MethodChannel('aawara/share');

  final SheetSharer _sheet;
  final Future<Directory> Function() _tempDir;
  final String facebookAppId;

  /// Writes [bytes] to `<temp>/share/<name>`, the folder MainActivity's
  /// FileProvider exposes. Returns the path.
  Future<String> writeTemp(Uint8List bytes, String name) async {
    final dir = Directory('${(await _tempDir()).path}/share');
    await dir.create(recursive: true);
    await _clearOld(dir);
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// Share files are only needed while the target app reads them; anything
  /// older than a day is left over from earlier shares.
  Future<void> _clearOld(Directory dir) async {
    final cutoff = DateTime.now().subtract(const Duration(days: 1));
    try {
      await for (final f in dir.list()) {
        if (f is File && (await f.lastModified()).isBefore(cutoff)) {
          await f.delete();
        }
      }
    } on FileSystemException {
      // Best effort: a file in use or already gone is fine.
    }
  }

  Future<ShareOutcome> shareSheet(
    String path, {
    String? text,
    String mime = 'image/png',
  }) async {
    await _sheet(path, text: text, mime: mime);
    return ShareOutcome.sheet;
  }

  /// [sticker] marks a transparent card that Instagram should place as a
  /// movable sticker (only used when a Facebook App ID is configured).
  /// A video ([mime] `video/mp4`) becomes the story's background.
  Future<ShareOutcome> instagramStory(
    String path, {
    bool sticker = false,
    String mime = 'image/png',
  }) => _viaChannel(
    'instagramStory',
    {'path': path, 'appId': facebookAppId, 'sticker': sticker, 'mime': mime},
    path,
    success: ShareOutcome.opened,
    mime: mime,
  );

  /// Puts the image on the clipboard to paste into any app.
  Future<ShareOutcome> copyImage(String path) => _viaChannel(
    'copyImage',
    {'path': path},
    path,
    success: ShareOutcome.copied,
  );

  Future<ShareOutcome> whatsApp(String path, {String mime = 'image/png'}) =>
      _viaChannel(
        'toPackage',
        {'path': path, 'package': 'com.whatsapp', 'mime': mime},
        path,
        success: ShareOutcome.opened,
        mime: mime,
      );

  /// Images go to Pictures/Aawara Run, videos to Movies/Aawara Run.
  Future<ShareOutcome> saveToGallery(
    String path, {
    required String name,
    String mime = 'image/png',
  }) => _viaChannel(
    'saveToGallery',
    {'path': path, 'name': name, 'mime': mime},
    path,
    success: ShareOutcome.saved,
    mime: mime,
  );

  Future<ShareOutcome> _viaChannel(
    String method,
    Map<String, Object> args,
    String path, {
    required ShareOutcome success,
    String mime = 'image/png',
  }) async {
    try {
      final ok = await _channel.invokeMethod<bool>(method, args);
      if (ok == true) return success;
    } on MissingPluginException {
      // No Android channel (iOS, desktop, tests).
    } on PlatformException {
      // The target refused the file; the share sheet still works.
    }
    return shareSheet(path, mime: mime);
  }
}
