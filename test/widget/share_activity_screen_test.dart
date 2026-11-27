import 'dart:io';
import 'dart:ui' as ui;

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/share/share_service.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/share_data.dart';
import 'package:aawara_run/presentation/screens/share_activity_screen.dart';
import 'package:aawara_run/presentation/share/share_card.dart';
import 'package:aawara_run/presentation/share/share_template.dart';
import 'package:aawara_run/presentation/widgets/common.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'share_card_test.dart' as cards;

class _FakeShare extends ShareService {
  _FakeShare(Directory dir)
      : super(
          tempDir: () async => dir,
          sheet: (path, {text, mime = 'image/png'}) async {},
        );

  final calls = <(String, String)>[];

  @override
  Future<ShareOutcome> instagramStory(String path, {bool sticker = false}) async {
    calls.add(('instagram', path));
    return ShareOutcome.opened;
  }

  @override
  Future<ShareOutcome> whatsApp(String path, {String mime = 'image/png'}) async {
    calls.add(('whatsapp', path));
    return ShareOutcome.opened;
  }

  @override
  Future<ShareOutcome> saveToGallery(String path, {required String name}) async {
    calls.add(('save', path));
    return ShareOutcome.saved;
  }

  @override
  Future<ShareOutcome> shareSheet(String path,
      {String? text, String mime = 'image/png'}) async {
    calls.add(('sheet', path));
    return ShareOutcome.sheet;
  }
}

List<TrackPoint> _track() => [
      for (var i = 0; i < 30; i++)
        TrackPoint(
          point: GpsPoint(
            lat: 12.97 + i * 0.0003,
            lon: 77.59,
            timestamp: DateTime(2026, 11, 27, 7).add(Duration(seconds: i * 10)),
          ),
          cumulativeMeters: i * 33.0,
          elapsed: Duration(seconds: i * 10),
          moving: Duration(seconds: i * 10),
        ),
    ];

void main() {
  late AppDatabase db;
  late Directory tmp;
  late _FakeShare share;
  String? picked;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('share_screen');
    share = _FakeShare(tmp);
    picked = null;
  });

  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump();
    }
  }

  Future<void> pump(WidgetTester tester, {ShareData? data}) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    final d = data ?? cards.full();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        shareDataProvider(d.activityId).overrideWith((ref) async => d),
        activityTrackProvider(d.activityId).overrideWith((ref) async => _track()),
        shareServiceProvider.overrideWithValue(share),
        photoPickerProvider.overrideWithValue(() async => picked),
      ],
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: ShareActivityScreen(activityId: d.activityId),
      ),
    ));
    await settle(tester);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    await tester.ensureVisible(f);
    await tester.tap(f);
    await settle(tester);
  }

  /// Exports rasterise and write files in real time; wait for [done].
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 150 && !done(); i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await settle(tester);
  }

  ShareTemplate shown(WidgetTester tester) =>
      tester.widget<ShareCard>(find.byType(ShareCard)).template;

  testWidgets('only offered templates appear and a chip switches the card',
      (tester) async {
    await pump(tester, data: cards.manual());
    expect(find.byKey(const Key('template-routeOnly')), findsNothing);
    expect(find.byKey(const Key('target-gpx')), findsNothing);
    await tapKey(tester, 'template-statsGrid');
    expect(shown(tester), ShareTemplate.statsGrid);
  });

  testWidgets('Save exports a 1080×1920 PNG and confirms', (tester) async {
    await pump(tester);
    await tapKey(tester, 'target-save');
    await until(tester, () => share.calls.isNotEmpty);
    expect(share.calls.single.$1, 'save');
    final path = share.calls.single.$2;
    expect(path, endsWith('.png'));
    final size = await tester.runAsync(() async {
      final codec =
          await ui.instantiateImageCodec(File(path).readAsBytesSync());
      final frame = await codec.getNextFrame();
      return (frame.image.width, frame.image.height);
    });
    expect(size, (1080, 1920));
    expect(find.text('Saved to Photos'), findsOneWidget);
  });

  testWidgets('Instagram and WhatsApp receive the card', (tester) async {
    await pump(tester);
    await tapKey(tester, 'target-instagram');
    await until(tester, () => share.calls.isNotEmpty);
    await tapKey(tester, 'target-whatsapp');
    await until(tester, () => share.calls.length == 2);
    expect(share.calls.map((c) => c.$1), ['instagram', 'whatsapp']);
  });

  testWidgets('GPX shares a .gpx file', (tester) async {
    await pump(tester);
    await tapKey(tester, 'target-gpx');
    await until(tester, () => share.calls.isNotEmpty);
    expect(share.calls.single.$1, 'sheet');
    expect(share.calls.single.$2, endsWith('.gpx'));
    expect(File(share.calls.single.$2).readAsStringSync(), contains('<gpx'));
  });

  testWidgets('the name toggle hides the athlete', (tester) async {
    await pump(tester);
    expect(find.text('Rajat'), findsOneWidget);
    await tapKey(tester, 'athlete-toggle');
    expect(find.text('Rajat'), findsNothing);
  });

  testWidgets('a cancelled photo pick keeps the transparent background',
      (tester) async {
    await pump(tester);
    await tapKey(tester, 'bg-photo');
    expect(find.byKey(const Key('photo-background')), findsNothing);
    expect(
        tester.widget<AppChip>(find.byKey(const Key('bg-transparent'))).selected,
        isTrue);
  });

  testWidgets('a picked photo becomes the background', (tester) async {
    final file = File('${tmp.path}/photo.png');
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(Colors.teal, BlendMode.src);
      final img = await recorder.endRecording().toImage(8, 8);
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      file.writeAsBytesSync(png!.buffer.asUint8List());
    });
    picked = file.path;
    await pump(tester);
    await tapKey(tester, 'bg-photo');
    expect(find.byKey(const Key('photo-background')), findsOneWidget);
    expect(
        tester.widget<AppChip>(find.byKey(const Key('bg-photo'))).selected,
        isTrue);
  });

  testWidgets('a missing activity shows a message, not a spinner',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        shareDataProvider('gone').overrideWith((ref) async => null),
      ],
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: const ShareActivityScreen(activityId: 'gone'),
      ),
    ));
    await settle(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('This activity is no longer available'), findsOneWidget);
  });

  testWidgets('GPX stays available when the whole route is hidden',
      (tester) async {
    final hidden = cards.manual();
    await pump(
      tester,
      data: ShareData(
        activityId: 'h',
        name: hidden.name,
        sport: hidden.sport,
        startedAt: hidden.startedAt,
        distanceMeters: 800,
        moving: hidden.moving,
        elevationGain: 0,
        avgPaceSecondsPerKm: 360,
        avgSpeedKmh: 10,
        calories: 50,
        hasTrack: true,
      ),
    );
    expect(find.byKey(const Key('target-gpx')), findsOneWidget);
  });

  testWidgets('the preview frame stays visible on a dark background',
      (tester) async {
    await pump(tester);
    await tapKey(tester, 'bg-dark');
    final frame = tester.widget<Container>(
        find.byKey(const Key('share-preview-frame')));
    final border = (frame.foregroundDecoration as BoxDecoration).border;
    expect(border, isNotNull);
  });
}
