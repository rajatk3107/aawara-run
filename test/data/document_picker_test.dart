import 'package:aawara_run/data/backup/document_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('aawara/files');
  final calls = <MethodCall>[];
  Object? reply;

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return reply;
    });
  });
  tearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, null));

  test('saveAs sends the file, name and type', () async {
    reply = true;
    final saved = await const DocumentPicker()
        .saveAs('/tmp/b.zip', name: 'aawara-run-backup-2026-11-27.zip');
    expect(saved, isTrue);
    expect(calls.single.method, 'saveAs');
    expect(calls.single.arguments, {
      'path': '/tmp/b.zip',
      'name': 'aawara-run-backup-2026-11-27.zip',
      'mime': 'application/zip',
    });
  });

  test('a cancelled save is false', () async {
    reply = false;
    expect(await const DocumentPicker().saveAs('/tmp/b.zip', name: 'b.zip'),
        isFalse);
  });

  test('open returns the copied path, or null when cancelled', () async {
    reply = '/cache/restore/b.zip';
    expect(await const DocumentPicker().open(), '/cache/restore/b.zip');
    expect(calls.single.method, 'open');
    expect((calls.single.arguments as Map)['mimes'], contains('application/zip'));
    reply = null;
    expect(await const DocumentPicker().open(), isNull);
  });
}
