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
    expect(calls.single.arguments, {
      'path': '/x/card.png',
      'appId': '',
      'sticker': false,
      'mime': 'image/png',
    });
  });

  test('Instagram present opens it and skips the sheet', () async {
    answer((_) => true);
    final outcome = await service(
      appId: '123',
    ).instagramStory('/x/card.png', sticker: true);
    expect(outcome, ShareOutcome.opened);
    expect(sheet, isEmpty);
    expect(calls.single.arguments, {
      'path': '/x/card.png',
      'appId': '123',
      'sticker': true,
      'mime': 'image/png',
    });
  });

  test('without the platform channel (iOS, tests) the sheet is used', () async {
    expect(await service().instagramStory('/x/a.png'), ShareOutcome.sheet);
    expect(await service().whatsApp('/x/a.png'), ShareOutcome.sheet);
    expect(
      await service().saveToGallery('/x/a.png', name: 'a.png'),
      ShareOutcome.sheet,
    );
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
    expect(calls.single.arguments, {
      'path': '/x/a.png',
      'package': 'com.whatsapp',
      'mime': 'image/png',
    });
  });

  test('saving to the gallery reports saved', () async {
    answer((_) => true);
    expect(
      await service().saveToGallery('/x/a.png', name: 'run.png'),
      ShareOutcome.saved,
    );
    expect(calls.single.arguments, {
      'path': '/x/a.png',
      'name': 'run.png',
      'mime': 'image/png',
    });
    expect(sheet, isEmpty);
  });

  test('copying puts the image on the clipboard', () async {
    answer((_) => true);
    expect(await service().copyImage('/x/a.png'), ShareOutcome.copied);
    expect(calls.single.method, 'copyImage');
    expect(calls.single.arguments, {'path': '/x/a.png'});
  });

  test('a video keeps its type for the gallery and the story', () async {
    answer((_) => true);
    await service().saveToGallery('/x/r.mp4', name: 'r.mp4', mime: 'video/mp4');
    await service().instagramStory('/x/r.mp4', mime: 'video/mp4');
    expect(calls.map((c) => (c.arguments as Map)['mime']), [
      'video/mp4',
      'video/mp4',
    ]);
  });

  test('share files are written under the temp share folder', () async {
    final path = await service().writeTemp(
      Uint8List.fromList([1, 2, 3]),
      'card.png',
    );
    expect(path, '${tmp.path}/share/card.png');
    expect(File(path).readAsBytesSync(), [1, 2, 3]);
  });

  test('writing a share file clears ones older than a day', () async {
    final dir = Directory('${tmp.path}/share')..createSync(recursive: true);
    final old = File('${dir.path}/old.png')..writeAsBytesSync([1]);
    old.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 2)));
    final recent = File('${dir.path}/recent.png')..writeAsBytesSync([2]);
    await service().writeTemp(Uint8List.fromList([3]), 'new.png');
    expect(old.existsSync(), isFalse);
    expect(recent.existsSync(), isTrue);
  });

  test('file names keep letters from any script', () {
    expect(safeFileStem('Morning Run!'), 'Morning-Run');
    expect(safeFileStem('सुबह की दौड़'), 'सुबह-की-दौड़');
    expect(safeFileStem('  ***  '), 'activity');
  });
}
