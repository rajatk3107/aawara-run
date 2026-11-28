import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/share/share_service.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/share_data.dart';
import 'package:aawara_run/domain/models/weather.dart';
import 'package:aawara_run/presentation/screens/share_activity_screen.dart';
import 'package:aawara_run/presentation/screens/share_preview_screen.dart';
import 'package:aawara_run/presentation/share/share_composition.dart';
import 'package:aawara_run/presentation/share/share_map.dart';
import 'package:aawara_run/data/maps/tile_sources.dart';
import 'package:aawara_run/domain/models/activity_photo.dart';
import 'package:aawara_run/application/replay_video_exporter.dart';
import 'package:aawara_run/data/maps/static_map.dart';
import 'package:aawara_run/data/share/video_encoder.dart';
import 'package:flutter/services.dart';
import 'package:aawara_run/presentation/share/share_template.dart';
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
  Future<ShareOutcome> instagramStory(
    String path, {
    bool sticker = false,
    String mime = 'image/png',
  }) async {
    calls.add(('instagram', path));
    return ShareOutcome.opened;
  }

  @override
  Future<ShareOutcome> whatsApp(
    String path, {
    String mime = 'image/png',
  }) async {
    calls.add(('whatsapp', path));
    return ShareOutcome.opened;
  }

  @override
  Future<ShareOutcome> saveToGallery(
    String path, {
    required String name,
    String mime = 'image/png',
  }) async {
    calls.add(('save', path));
    return ShareOutcome.saved;
  }

  @override
  Future<ShareOutcome> copyImage(String path) async {
    calls.add(('copy', path));
    return ShareOutcome.copied;
  }

  @override
  Future<ShareOutcome> shareSheet(
    String path, {
    String? text,
    String mime = 'image/png',
  }) async {
    calls.add(('sheet', path));
    return ShareOutcome.sheet;
  }
}

class _NoEncoder implements VideoEncoder {
  @override
  Future<void> addFrame(Uint8List rgba) async {}
  @override
  Future<void> cancel() async {}
  @override
  Future<void> finish() async {}
  @override
  Future<void> start(
    String path, {
    required int width,
    required int height,
    required int fps,
    int bitrate = 6000000,
  }) async {}
}

class _FakeExporter extends ReplayVideoExporter {
  _FakeExporter(Directory dir)
    : super(encoder: _NoEncoder(), tempDir: () async => dir);

  int runs = 0;

  @override
  Future<String?> export(
    ShareData data, {
    StaticMap? map,
    void Function(double fraction)? onProgress,
    bool Function()? isCancelled,
  }) async {
    runs++;
    onProgress?.call(1);
    final dir = Directory('${(await tempDir()).path}/share')
      ..createSync(recursive: true);
    return (File('${dir.path}/replay.mp4')..writeAsBytesSync([0])).path;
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
  late _FakeExporter exporter;
  String? picked;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('share_screen');
    share = _FakeShare(tmp);
    exporter = _FakeExporter(tmp);
    picked = null;
  });

  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> pump(
    WidgetTester tester, {
    ShareData? data,
    ShareTemplate? initial,
    List<ActivityPhoto> photos = const [],
  }) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    final d = data ?? cards.full();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          shareDataProvider(d.activityId).overrideWith((ref) async => d),
          activityTrackProvider(
            d.activityId,
          ).overrideWith((ref) async => _track()),
          shareServiceProvider.overrideWithValue(share),
          photoPickerProvider.overrideWithValue(() async => picked),
          tileFetcherProvider.overrideWithValue((url) async => null),
          replayExporterProvider.overrideWithValue(exporter),
          activityPhotosProvider(
            d.activityId,
          ).overrideWith((ref) => Stream.value(photos)),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: ShareActivityScreen(
            activityId: d.activityId,
            initialTemplate: initial,
          ),
        ),
      ),
    );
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
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await settle(tester);
  }

  Finder tile(ShareTemplate t) => find.byKey(Key('share-tile-${t.name}'));

  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(
      f,
      300,
      scrollable: find.descendant(
        of: find.byKey(const Key('share-grid')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pump();
  }

  bool isSelected(ShareTemplate t) => find
      .descendant(
        of: tile(t),
        matching: find.byKey(const Key('share-selected')),
      )
      .evaluate()
      .isNotEmpty;

  /// The card that gets exported (hidden behind the grid).
  ShareComposition exported(WidgetTester tester) =>
      tester.widget<ShareComposition>(find.byType(ShareComposition).first);

  Future<String> writePng(Color color) async {
    final file = File('${tmp.path}/photo-${color.toARGB32()}.png');
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(color, BlendMode.src);
    final img = await recorder.endRecording().toImage(8, 8);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    file.writeAsBytesSync(png!.buffer.asUint8List());
    return file.path;
  }

  testWidgets('the grid offers each design the activity can use', (
    tester,
  ) async {
    await pump(tester);
    expect(tile(ShareTemplate.prMedal), findsOneWidget);
    await scrollTo(tester, tile(ShareTemplate.replay));
    expect(tile(ShareTemplate.replay), findsOneWidget);
  });

  testWidgets('a manual activity gets no route designs and no GPX', (
    tester,
  ) async {
    await pump(tester, data: cards.manual());
    await scrollTo(tester, tile(ShareTemplate.story));
    expect(tile(ShareTemplate.mapCard), findsNothing);
    expect(tile(ShareTemplate.routeOnly), findsNothing);
    expect(find.byKey(const Key('target-gpx')), findsNothing);
  });

  testWidgets('tapping a tile selects it for export', (tester) async {
    await pump(tester);
    expect(isSelected(ShareTemplate.prMedal), isTrue);
    await tester.tap(tile(ShareTemplate.statsGrid));
    await settle(tester);
    expect(isSelected(ShareTemplate.statsGrid), isTrue);
    expect(isSelected(ShareTemplate.prMedal), isFalse);
    expect(exported(tester).template, ShareTemplate.statsGrid);
  });

  testWidgets('the requested design opens selected', (tester) async {
    await pump(tester, initial: ShareTemplate.splits);
    expect(exported(tester).template, ShareTemplate.splits);
  });

  testWidgets('Save exports the selected design at 1080×1920', (tester) async {
    await pump(tester);
    await tester.tap(tile(ShareTemplate.statsGrid));
    await settle(tester);
    await tapKey(tester, 'target-save');
    await until(tester, () => share.calls.isNotEmpty);
    expect(share.calls.single.$1, 'save');
    final path = share.calls.single.$2;
    expect(path, contains('statsGrid'));
    final size = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(
        File(path).readAsBytesSync(),
      );
      final frame = await codec.getNextFrame();
      return (frame.image.width, frame.image.height);
    });
    expect(size, (1080, 1920));
    expect(find.text('Saved to Photos'), findsOneWidget);
  });

  testWidgets('Copy puts the image on the clipboard', (tester) async {
    await pump(tester);
    await tapKey(tester, 'target-copy');
    await until(tester, () => share.calls.isNotEmpty);
    expect(share.calls.single.$1, 'copy');
    expect(find.text('Copied — paste it anywhere'), findsOneWidget);
  });

  testWidgets('Story, WhatsApp and More receive the card', (tester) async {
    await pump(tester);
    await tapKey(tester, 'target-instagram');
    await until(tester, () => share.calls.isNotEmpty);
    await tapKey(tester, 'target-whatsapp');
    await until(tester, () => share.calls.length == 2);
    await tapKey(tester, 'target-more');
    await until(tester, () => share.calls.length == 3);
    expect(share.calls.map((c) => c.$1), ['instagram', 'whatsapp', 'sheet']);
  });

  testWidgets('tapping the selected tile opens the big preview', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(tile(ShareTemplate.prMedal));
    await tester.pumpAndSettle();
    expect(find.byType(SharePreviewScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('preview-done')));
    await tester.pumpAndSettle();
    expect(find.byType(SharePreviewScreen), findsNothing);
  });

  testWidgets('a dark background puts map designs on the dark map', (
    tester,
  ) async {
    await pump(tester);
    await scrollTo(tester, tile(ShareTemplate.mapCard));
    ShareMapView map() => tester.widget<ShareMapView>(
      find.descendant(
        of: tile(ShareTemplate.mapCard),
        matching: find.byType(ShareMapView),
      ),
    );
    expect(map().sourceId, TileSource.esriLight.id);
    await tester.tap(find.byKey(const Key('share-background')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bg-dark')));
    await settle(tester);
    expect(map().sourceId, TileSource.esriDark.id);
  });

  testWidgets('GPX shares a .gpx file', (tester) async {
    await pump(tester);
    await tapKey(tester, 'target-gpx');
    await until(tester, () => share.calls.isNotEmpty);
    expect(share.calls.single.$1, 'sheet');
    expect(share.calls.single.$2, endsWith('.gpx'));
    expect(File(share.calls.single.$2).readAsStringSync(), contains('<gpx'));
  });

  testWidgets('GPX keeps a name outside ASCII intact', (tester) async {
    final full = cards.full();
    await pump(
      tester,
      data: ShareData(
        activityId: full.activityId,
        name: 'झील की दौड़ ☀',
        sport: full.sport,
        startedAt: full.startedAt,
        distanceMeters: full.distanceMeters,
        moving: full.moving,
        elevationGain: full.elevationGain,
        avgPaceSecondsPerKm: full.avgPaceSecondsPerKm,
        avgSpeedKmh: full.avgSpeedKmh,
        calories: full.calories,
        hasTrack: true,
      ),
    );
    await tapKey(tester, 'target-gpx');
    await until(tester, () => share.calls.isNotEmpty);
    final text = utf8.decode(File(share.calls.single.$2).readAsBytesSync());
    expect(text, contains('<name>झील की दौड़ ☀</name>'));
  });

  testWidgets('weather shows on cards and can be hidden', (tester) async {
    final full = cards.full();
    await pump(
      tester,
      data: ShareData(
        activityId: full.activityId,
        name: full.name,
        sport: full.sport,
        startedAt: full.startedAt,
        distanceMeters: full.distanceMeters,
        moving: full.moving,
        elevationGain: full.elevationGain,
        avgPaceSecondsPerKm: full.avgPaceSecondsPerKm,
        avgSpeedKmh: full.avgSpeedKmh,
        calories: full.calories,
        route: full.route,
        hasTrack: true,
        weather: const Weather(
          temperature: 24.4,
          feelsLike: 26,
          humidity: 60,
          windKmh: 12,
          code: 0,
        ),
      ),
    );
    expect(find.byKey(const Key('weather-toggle')), findsOneWidget);
    expect(find.textContaining('24° · Clear'), findsWidgets);
    await tester.tap(find.byKey(const Key('weather-toggle')));
    await settle(tester);
    expect(find.textContaining('24° · Clear'), findsNothing);
  });

  testWidgets('without weather there is no weather toggle', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('weather-toggle')), findsNothing);
  });

  testWidgets('the name toggle hides the athlete', (tester) async {
    await pump(tester);
    await tester.tap(tile(ShareTemplate.statsGrid));
    await settle(tester);
    expect(find.text('Rajat'), findsWidgets);
    await tapKey(tester, 'athlete-toggle');
    expect(find.text('Rajat'), findsNothing);
  });

  testWidgets('a cancelled photo pick keeps the clear background', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('share-background')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bg-photo')));
    await settle(tester);
    expect(find.byKey(const Key('photo-background')), findsNothing);
    expect(exported(tester).background, ShareBackground.clear);
  });

  testWidgets('an activity photo can be the background', (tester) async {
    final path = (await tester.runAsync(() => writePng(Colors.teal)))!;
    await pump(
      tester,
      photos: [
        ActivityPhoto(
          id: 'p1',
          activityId: 'a',
          path: path,
          addedAt: DateTime(2026, 11, 27),
        ),
      ],
    );
    await tester.tap(tile(ShareTemplate.statsGrid));
    await settle(tester);
    await tester.tap(find.byKey(const Key('share-background')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bg-photo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bg-activity-photo-0')));
    await settle(tester);
    expect(exported(tester).background, ShareBackground.photo);
    expect(exported(tester).photoPath, path);
    expect(find.byKey(const Key('photo-background')), findsWidgets);
  });

  testWidgets('a gallery photo works when the activity has none', (
    tester,
  ) async {
    picked = (await tester.runAsync(() => writePng(Colors.orange)))!;
    await pump(tester);
    await tester.tap(find.byKey(const Key('share-background')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bg-photo')));
    await settle(tester);
    expect(exported(tester).photoPath, picked);
  });

  testWidgets('a missing activity shows a message, not a spinner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          shareDataProvider('gone').overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const ShareActivityScreen(activityId: 'gone'),
        ),
      ),
    );
    await settle(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('This activity is no longer available'), findsOneWidget);
  });

  testWidgets('GPX stays available when the whole route is hidden', (
    tester,
  ) async {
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

  testWidgets('the replay is sent as an MP4, made once, with no Copy', (
    tester,
  ) async {
    await pump(tester);
    await scrollTo(tester, tile(ShareTemplate.replay));
    await tester.tap(tile(ShareTemplate.replay));
    await settle(tester);
    expect(isSelected(ShareTemplate.replay), isTrue);
    expect(find.byKey(const Key('target-copy')), findsNothing);
    await tapKey(tester, 'target-save');
    await until(tester, () => share.calls.isNotEmpty);
    expect(share.calls.single.$1, 'save');
    expect(share.calls.single.$2, endsWith('.mp4'));
    expect(find.text('Saved to Videos'), findsOneWidget);
    await tapKey(tester, 'target-more');
    await until(tester, () => share.calls.length == 2);
    expect(exporter.runs, 1);
  });
}
