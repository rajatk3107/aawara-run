import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/domain/models/share_data.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/presentation/share/card_capture.dart';
import 'package:aawara_run/presentation/share/share_card.dart';
import 'package:aawara_run/presentation/share/share_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ShareData full() => ShareData(
      activityId: 'a',
      name: 'Morning Run',
      sport: SportType.run,
      startedAt: DateTime(2026, 11, 27, 7),
      distanceMeters: 5240,
      moving: const Duration(seconds: 1731),
      elevationGain: 42,
      avgPaceSecondsPerKm: 330,
      avgSpeedKmh: 10.9,
      calories: 380,
      route: [
        for (var i = 0; i < 60; i++)
          (12.97 + i * 0.0003, 77.59 + math.sin(i / 8) * 0.002),
      ],
      splits: const [
        Duration(seconds: 335), Duration(seconds: 328), Duration(seconds: 331),
        Duration(seconds: 322), Duration(seconds: 318),
      ],
      prs: const [SharePr(label: '1K', seconds: 300), SharePr(label: '5K', seconds: 1700)],
      athleteName: 'Rajat',
      hasTrack: true,
    );

ShareData manual() => ShareData(
      activityId: 'm',
      name: 'Treadmill',
      sport: SportType.run,
      startedAt: DateTime(2026, 11, 2, 7),
      distanceMeters: 5000,
      moving: const Duration(minutes: 30),
      elevationGain: 0,
      avgPaceSecondsPerKm: 360,
      avgSpeedKmh: 10,
      calories: 300,
      isManual: true,
      athleteName: 'Rajat',
    );

void main() {
  Future<void> pumpCard(WidgetTester tester, Widget card) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: Center(child: card)),
    ));
    await tester.pump();
  }

  for (final t in ShareTemplate.values) {
    testWidgets('${t.label} renders at 360×640 without overflow',
        (tester) async {
      await pumpCard(tester, ShareCard(template: t, data: full()));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(ShareCard)), const Size(360, 640));
    });
  }

  test('a manual activity is offered the stats templates only', () {
    expect(ShareTemplate.availableFor(manual()).toSet(), {
      ShareTemplate.statsLine,
      ShareTemplate.statsGrid,
      ShareTemplate.ticket,
      ShareTemplate.chips,
      ShareTemplate.story,
    });
    expect(ShareTemplate.availableFor(full()), ShareTemplate.values);
  });

  testWidgets('a manual activity renders every offered template',
      (tester) async {
    for (final t in ShareTemplate.availableFor(manual())) {
      await pumpCard(tester, ShareCard(template: t, data: manual()));
      expect(tester.takeException(), isNull, reason: t.label);
    }
  });

  Future<(int, int, int)> captureCorner(
      WidgetTester tester, ShareTemplate t) async {
    final key = GlobalKey();
    await pumpCard(
      tester,
      RepaintBoundary(key: key, child: ShareCard(template: t, data: full())),
    );
    return (await tester.runAsync(() async {
      final image = await captureCardImage(key);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final alpha = bytes!.getUint8(3); // pixel (0, 0)
      final size = (image.width, image.height, alpha);
      image.dispose();
      return size;
    }))!;
  }

  testWidgets('a transparent sticker exports 1080×1920 with a clear corner',
      (tester) async {
    final (w, h, alpha) = await captureCorner(tester, ShareTemplate.statsLine);
    expect((w, h), (1080, 1920));
    expect(alpha, 0);
  });

  testWidgets('the map card is opaque', (tester) async {
    final (_, _, alpha) = await captureCorner(tester, ShareTemplate.mapCard);
    expect(alpha, 255);
    expect(ShareTemplate.mapCard.isOpaque, isTrue);
    expect(ShareTemplate.statsLine.isOpaque, isFalse);
  });

  testWidgets('capturePng returns PNG bytes', (tester) async {
    final key = GlobalKey();
    await pumpCard(
      tester,
      RepaintBoundary(
          key: key,
          child: ShareCard(template: ShareTemplate.statsGrid, data: full())),
    );
    final png = await tester.runAsync(() => capturePng(key));
    expect(png!.sublist(1, 4), 'PNG'.codeUnits);
  });

  testWidgets('hiding the athlete removes the name', (tester) async {
    await pumpCard(
        tester, ShareCard(template: ShareTemplate.statsGrid, data: full()));
    expect(find.text('Rajat'), findsOneWidget);
    await pumpCard(
        tester,
        ShareCard(
            template: ShareTemplate.statsGrid,
            data: full(),
            showAthlete: false));
    expect(find.text('Rajat'), findsNothing);
  });

  testWidgets('the PR medal shows the chosen record', (tester) async {
    await pumpCard(
        tester,
        ShareCard(
            template: ShareTemplate.prMedal, data: full(), prLabel: '1K'));
    expect(find.text('1K'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);
    await pumpCard(
        tester, ShareCard(template: ShareTemplate.prMedal, data: full()));
    expect(find.text('5K'), findsOneWidget, reason: 'defaults to the longest');
  });
}
