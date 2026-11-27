import 'dart:io';

import 'package:aawara_run/data/share/share_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('aawara/share');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;
  late List<String> sheet;
  late Directory tmp;

  setUp(() {
    calls = [];
    sheet = [];
    tmp = Directory.systemTemp.createTempSync('share_test');
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    tmp.deleteSync(recursive: true);
  });

  ShareService service({String appId = ''}) => ShareService(
        sheet: (path, {text, mime = 'image/png'}) async => sheet.add(path),
        tempDir: () async => tmp,
        facebookAppId: appId,
      );

  void answer(Object? Function(MethodCall call) reply) =>
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return reply(call);
      });

  test('Instagram missing falls back to the share sheet', () async {
    answer((_) => false);
    final outcome = await service().instagramStory('/x/card.png');
    expect(outcome, ShareOutcome.sheet);
    expect(sheet, ['/x/card.png']);
    expect(calls.single.method, 'instagramStory');
    expect(calls.single.arguments, {'path': '/x/card.png', 'appId': '', 'sticker': false});
  });

  test('Instagram present opens it and skips the sheet', () async {
    answer((_) => true);
    final outcome =
        await service(appId: '123').instagramStory('/x/card.png', sticker: true);
    expect(outcome, ShareOutcome.opened);
    expect(sheet, isEmpty);
    expect(calls.single.arguments, {'path': '/x/card.png', 'appId': '123', 'sticker': true});
  });

  test('without the platform channel (iOS, tests) the sheet is used', () async {
    expect(await service().instagramStory('/x/a.png'), ShareOutcome.sheet);
    expect(await service().whatsApp('/x/a.png'), ShareOutcome.sheet);
    expect(await service().saveToGallery('/x/a.png', name: 'a.png'),
        ShareOutcome.sheet);
    expect(sheet, ['/x/a.png', '/x/a.png', '/x/a.png']);
  });

  test('a platform error falls back to the sheet', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'share_failed');
    });
    expect(await service().whatsApp('/x/a.png'), ShareOutcome.sheet);
  });

  test('WhatsApp targets its package', () async {
    answer((_) => true);
    expect(await service().whatsApp('/x/a.png'), ShareOutcome.opened);
    expect(calls.single.method, 'toPackage');
    expect(calls.single.arguments,
        {'path': '/x/a.png', 'package': 'com.whatsapp', 'mime': 'image/png'});
  });

  test('saving to the gallery reports saved', () async {
    answer((_) => true);
    expect(await service().saveToGallery('/x/a.png', name: 'run.png'),
        ShareOutcome.saved);
    expect(calls.single.arguments, {'path': '/x/a.png', 'name': 'run.png'});
    expect(sheet, isEmpty);
  });

  test('share files are written under the temp share folder', () async {
    final path = await service()
        .writeTemp(Uint8List.fromList([1, 2, 3]), 'card.png');
    expect(path, '${tmp.path}/share/card.png');
    expect(File(path).readAsBytesSync(), [1, 2, 3]);
  });
}
