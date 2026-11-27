import 'dart:async';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/presentation/screens/run_screen.dart';
import 'package:aawara_run/presentation/screens/save_activity_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _Phased implements LocationSource {
  final _c = StreamController<GpsPoint>.broadcast();
  @override
  Stream<GpsPoint> get stream => _c.stream;
  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
  void feed(List<GpsPoint> pts) {
    for (final p in pts) {
      _c.add(p);
    }
  }
}

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      tileCacheProvider.overrideWith((ref) async => null),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  RunController run() => container.read(runControllerProvider);

  /// Stores settings before anything reads them. Offline maps keep these
  /// tests free of network tiles.
  Future<void> useSettings(WidgetTester tester,
          [RunSettings s = const RunSettings(useOnlineMaps: false)]) =>
      tester.runAsync(() => SettingsRepository(db).save(s));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump();
    }
  }

  Future<void> pumpRecord(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: RunScreen()),
      ),
    ));
    await settle(tester);
  }

  Future<_Phased> startRunning(WidgetTester tester) async {
    final src = _Phased();
    await tester.runAsync(() async {
      await container.read(settingsProvider.future);
      await run().start(src);
      src.feed(sim.straight(meters: 400));
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    return src;
  }

  Future<void> stopRun(WidgetTester tester) async {
    if (run().isRecording) await tester.runAsync(() => run().discard());
    await tester.pump();
  }

  testWidgets('in miles the cue chip counts miles', (tester) async {
    await useSettings(
        tester, const RunSettings(useOnlineMaps: false, useMiles: true));
    await pumpRecord(tester);
    await tester.tap(find.byKey(const Key('cue-chip')));
    await settle(tester);
    expect(find.text('Cues: every 1 mi'), findsOneWidget);
    final saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.audioCueIntervalMeters, closeTo(1609.344, 1e-6));
    await tester.tap(find.byKey(const Key('cue-chip')));
    await settle(tester);
    expect(find.text('Cues: every 0.5 mi'), findsOneWidget);
  });

  testWidgets('cue chip reflects the voice setting and cycles off/1 km/0.5 km',
      (tester) async {
    // Voice announcements are off by default, so the chip must say so.
    await useSettings(tester);
    await pumpRecord(tester);
    expect(find.byKey(const Key('sport-chip')), findsOneWidget);
    expect(find.text('Cues: off'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cue-chip')));
    await settle(tester);
    expect(find.text('Cues: every 1 km'), findsOneWidget);
    var saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.voiceAnnouncements, isTrue);
    expect(saved.audioCueIntervalMeters, 1000);
    await tester.tap(find.byKey(const Key('cue-chip')));
    await settle(tester);
    expect(find.text('Cues: every 0.5 km'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cue-chip')));
    await settle(tester);
    expect(find.text('Cues: off'), findsOneWidget);
    saved = await tester.runAsync(() => SettingsRepository(db).load());
    expect(saved!.voiceAnnouncements, isFalse);
  });

  testWidgets('running shows one Pause; paused shows Resume and Finish',
      (tester) async {
    await useSettings(tester);
    await startRunning(tester);
    await pumpRecord(tester);
    expect(find.byKey(const Key('pause-button')), findsOneWidget);
    expect(find.text('Finish'), findsNothing);
    await tester.tap(find.byKey(const Key('pause-button')));
    await tester.pump();
    expect(find.text('STOPPED'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('Finish'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.byKey(const Key('pause-button')), findsOneWidget);
    await stopRun(tester);
  });

  testWidgets('Stats/Map toggle switches the live view', (tester) async {
    await useSettings(tester);
    await startRunning(tester);
    await pumpRecord(tester);
    expect(find.byKey(const Key('live-map')), findsNothing);
    await tester.tap(find.text('Map'));
    await tester.pump();
    expect(find.byKey(const Key('live-map')), findsOneWidget);
    await tester.tap(find.text('Stats'));
    await tester.pump();
    expect(find.byKey(const Key('live-map')), findsNothing);
    await stopRun(tester);
  });

  testWidgets('Finish opens the Save screen without stopping the recording',
      (tester) async {
    await useSettings(tester);
    await startRunning(tester);
    await pumpRecord(tester);
    await tester.tap(find.byKey(const Key('pause-button')));
    await tester.pump();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(find.byType(SaveActivityScreen), findsOneWidget);
    expect(run().isRecording, isTrue);
    expect(run().isAwaitingSave, isTrue);
    await stopRun(tester);
  });

  testWidgets('auto-paused shows AUTO-PAUSED', (tester) async {
    await useSettings(
        tester, const RunSettings(useOnlineMaps: false, autoPauseRun: true));
    final src = await startRunning(tester);
    await tester.runAsync(() async {
      final last = sim.straight(meters: 400).last;
      src.feed([
        for (var i = 1; i <= 10; i++)
          GpsPoint(
            lat: last.lat,
            lon: last.lon,
            timestamp: last.timestamp.add(Duration(seconds: i)),
            accuracy: 5,
          ),
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await pumpRecord(tester);
    expect(run().isAutoPaused, isTrue);
    expect(find.text('AUTO-PAUSED'), findsOneWidget);
    await stopRun(tester);
  });
}
