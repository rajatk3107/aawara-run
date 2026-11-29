import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/domain/engines/exercise_log.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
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
    Duration(seconds: 335),
    Duration(seconds: 328),
    Duration(seconds: 331),
    Duration(seconds: 322),
    Duration(seconds: 318),
  ],
  prs: const [
    SharePr(label: '1K', seconds: 300),
    SharePr(label: '5K', seconds: 1700),
  ],
  athleteName: 'Rajat',
  hasTrack: true,
  track: [
    for (var i = 0; i < 60; i++)
      TrackPoint(
        point: GpsPoint(
          lat: 12.97 + i * 0.0003,
          lon: 77.59 + math.sin(i / 8) * 0.002,
          timestamp: DateTime(2026, 11, 27, 7).add(Duration(seconds: i * 29)),
        ),
        cumulativeMeters: i * 88.8,
        elapsed: Duration(seconds: i * 29),
        moving: Duration(seconds: i * 29),
      ),
  ],
  elevations: [for (var i = 0; i < 40; i++) 900 + 20 * math.sin(i / 6)],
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

ShareData gym() => ShareData(
  activityId: 'g',
  name: 'Morning workout',
  sport: SportType.weightTraining,
  startedAt: DateTime(2026, 11, 28, 7, 14),
  distanceMeters: 0,
  moving: const Duration(minutes: 63),
  elevationGain: 0,
  avgPaceSecondsPerKm: 0,
  avgSpeedKmh: 0,
  calories: 0,
  isManual: true,
  athleteName: 'Rajat',
  weightKg: 3582.5,
  sets: 20,
  reps: 183,
  exercises: ExerciseLog.parse(
    'Logged with hevyapp.com\n\n'
    'Iso-Lateral High Row (Machine)\nSet 1: 25 kg x 9\nSet 2: 30 kg x 7\n\n'
    'Incline Dumbbell Bench Press With A Very Long Name Indeed\n'
    'Set 1: 10 kg x 12\nSet 2: 10 kg x 12\n\n'
    'Deadlift (Barbell)\nSet 1: 120 kg x 2\n\n'
    'Bicep Curl (Dumbbell)\nSet 1: 5 kg x 22\n\n'
    'Hammer Curl (Dumbbell)\nSet 1: 7.5 kg x 10\n\n'
    'Triceps Pushdown\nSet 1: 20 kg x 12\n\n'
    'Lateral Raise\nSet 1: 6 kg x 15\n\n'
    'Leg Press\nSet 1: 100 kg x 10\n\n'
    'Treadmill\nSet 1: 0.3km - 6min\n',
  ),
);

const _exerciseTemplates = {
  ShareTemplate.muscles,
  ShareTemplate.musclesOnly,
  ShareTemplate.topExercise,
  ShareTemplate.exerciseList,
};

void main() {
  Future<void> pumpCard(WidgetTester tester, Widget card) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: Center(child: card)),
      ),
    );
    await tester.pump();
  }

  for (final t in ShareTemplate.values) {
    testWidgets('${t.label} renders at 360×640 without overflow', (
      tester,
    ) async {
      await pumpCard(
        tester,
        ShareCard(
          template: t,
          data: _exerciseTemplates.contains(t) ? gym() : full(),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(ShareCard)), const Size(360, 640));
    });
  }

  test('a manual activity is offered the stats templates only', () {
    expect(ShareTemplate.availableFor(manual()).toSet(), {
      ShareTemplate.statsLine,
      ShareTemplate.statsGrid,
      ShareTemplate.bigStack,
      ShareTemplate.dottedList,
      ShareTemplate.ticket,
      ShareTemplate.chips,
      ShareTemplate.sportBadge,
      ShareTemplate.startTime,
      ShareTemplate.dayStamp,
      ShareTemplate.story,
    });
    expect(ShareTemplate.availableFor(full()), [
      for (final t in ShareTemplate.values)
        if (!_exerciseTemplates.contains(t)) t,
    ]);
  });

  test('a logged gym session is offered the muscle and exercise designs', () {
    expect(
      ShareTemplate.availableFor(gym()).toSet(),
      containsAll(_exerciseTemplates),
    );
  });

  testWidgets('a gym session renders every offered template', (tester) async {
    for (final t in ShareTemplate.availableFor(gym())) {
      await pumpCard(tester, ShareCard(template: t, data: gym()));
      expect(tester.takeException(), isNull, reason: t.label);
    }
  });

  testWidgets('gym stickers show volume and sets, not just time', (
    tester,
  ) async {
    await pumpCard(
      tester,
      ShareCard(template: ShareTemplate.statsLine, data: gym()),
    );
    expect(find.text('VOLUME'), findsOneWidget);
    expect(find.text('3,582'), findsOneWidget);
    expect(find.text('SETS'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
  });

  testWidgets('the muscle design names the worked muscles', (tester) async {
    await pumpCard(
      tester,
      ShareCard(template: ShareTemplate.musclesOnly, data: gym()),
    );
    expect(find.textContaining('BACK'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('a manual activity renders every offered template', (
    tester,
  ) async {
    for (final t in ShareTemplate.availableFor(manual())) {
      await pumpCard(tester, ShareCard(template: t, data: manual()));
      expect(tester.takeException(), isNull, reason: t.label);
    }
  });

  Future<(int, int, int)> captureCorner(
    WidgetTester tester,
    ShareTemplate t,
  ) async {
    final key = GlobalKey();
    await pumpCard(
      tester,
      RepaintBoundary(
        key: key,
        child: ShareCard(template: t, data: full()),
      ),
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

  testWidgets('a transparent sticker exports 1080×1920 with a clear corner', (
    tester,
  ) async {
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
        child: ShareCard(template: ShareTemplate.statsGrid, data: full()),
      ),
    );
    final png = await tester.runAsync(() => capturePng(key));
    expect(png!.sublist(1, 4), 'PNG'.codeUnits);
  });

  testWidgets('hiding the athlete removes the name', (tester) async {
    await pumpCard(
      tester,
      ShareCard(template: ShareTemplate.statsGrid, data: full()),
    );
    expect(find.text('Rajat'), findsOneWidget);
    await pumpCard(
      tester,
      ShareCard(
        template: ShareTemplate.statsGrid,
        data: full(),
        showAthlete: false,
      ),
    );
    expect(find.text('Rajat'), findsNothing);
  });

  testWidgets('the PR medal shows the chosen record', (tester) async {
    await pumpCard(
      tester,
      ShareCard(template: ShareTemplate.prMedal, data: full(), prLabel: '1K'),
    );
    expect(find.text('1K'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);
    await pumpCard(
      tester,
      ShareCard(template: ShareTemplate.prMedal, data: full()),
    );
    expect(find.text('5K'), findsOneWidget, reason: 'defaults to the longest');
  });

  testWidgets('map designs draw the map the screen provides', (tester) async {
    for (final t in [
      ShareTemplate.mapCard,
      ShareTemplate.mapFull,
      ShareTemplate.mapStory,
    ]) {
      expect(t.mapLayout, isNotNull, reason: t.label);
      await pumpCard(
        tester,
        ShareCard(
          template: t,
          data: full(),
          mapBuilder: (layout) =>
              SizedBox.fromSize(key: const Key('given-map'), size: layout.size),
        ),
      );
      expect(
        find.byKey(const Key('given-map')),
        findsOneWidget,
        reason: t.label,
      );
      await pumpCard(tester, ShareCard(template: t, data: full()));
      expect(
        find.byKey(const Key('drawn-map')),
        findsOneWidget,
        reason: t.label,
      );
    }
  });

  test('full-frame designs are opaque and the replay is a video', () {
    for (final t in [
      ShareTemplate.mapCard,
      ShareTemplate.mapFull,
      ShareTemplate.mapStory,
      ShareTemplate.story,
      ShareTemplate.replay,
    ]) {
      expect(t.isOpaque, isTrue, reason: t.label);
    }
    expect(ShareTemplate.replay.isVideo, isTrue);
    expect(ShareTemplate.mapCard.isVideo, isFalse);
  });

  test('elevation needs a profile and some climb', () {
    final flat = full().copyWith(elevations: const []);
    expect(
      ShareTemplate.availableFor(flat),
      isNot(contains(ShareTemplate.elevation)),
    );
    expect(
      ShareTemplate.availableFor(full()),
      contains(ShareTemplate.elevation),
    );
  });

  testWidgets('the replay paints its first frame too', (tester) async {
    await pumpCard(
      tester,
      ShareCard(
        template: ShareTemplate.replay,
        data: full(),
        replayProgress: 0,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
