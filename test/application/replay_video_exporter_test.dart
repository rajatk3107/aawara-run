import 'dart:io';
import 'dart:typed_data';

import 'package:aawara_run/application/replay_video_exporter.dart';
import 'package:aawara_run/data/share/video_encoder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../widget/share_card_test.dart' as cards;

class _FakeEncoder implements VideoEncoder {
  final log = <String>[];
  final frames = <int>[];
  String? path;

  @override
  Future<void> start(
    String path, {
    required int width,
    required int height,
    required int fps,
    int bitrate = 6000000,
  }) async {
    this.path = path;
    log.add('start $width×$height@$fps');
    File(path).writeAsBytesSync([0]);
  }

  @override
  Future<void> addFrame(Uint8List rgba) async => frames.add(rgba.length);

  @override
  Future<void> finish() async => log.add('finish');

  @override
  Future<void> cancel() async => log.add('cancel');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;
  late _FakeEncoder encoder;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('replay');
    encoder = _FakeEncoder();
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  ReplayVideoExporter exporter() => ReplayVideoExporter(
    encoder: encoder,
    tempDir: () async => tmp,
    width: 72,
    height: 128,
  );

  test('the video is 720×1280 at 30 fps: 8 s of motion and a 1.5 s hold', () {
    final e = ReplayVideoExporter(encoder: encoder, tempDir: () async => tmp);
    expect((e.width, e.height, e.fps), (720, 1280, 30));
    expect(e.frameCount, 285);
  });

  test('export paints every frame, finishes and returns the mp4', () async {
    final progress = <double>[];
    final path = await exporter().export(
      cards.full(),
      onProgress: progress.add,
    );
    expect(path, endsWith('.mp4'));
    expect(path, startsWith('${tmp.path}/share/'));
    expect(encoder.log, ['start 72×128@30', 'finish']);
    expect(encoder.frames, hasLength(285));
    expect(encoder.frames.toSet(), {72 * 128 * 4});
    expect(progress.last, 1.0);
  });

  test('cancelling stops, releases the encoder and leaves no file', () async {
    var n = 0;
    final path = await exporter().export(
      cards.full(),
      onProgress: (_) => n++,
      isCancelled: () => n >= 10,
    );
    expect(path, isNull);
    expect(encoder.log.last, 'cancel');
    expect(encoder.log, isNot(contains('finish')));
    expect(encoder.frames.length, 10);
    expect(File(encoder.path!).existsSync(), isFalse);
  });
}
