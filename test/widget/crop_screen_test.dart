import 'dart:async';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/voice/voice_announcer.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/presentation/screens/crop_activity_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _Src implements LocationSource {
  final _c = StreamController<GpsPoint>.broadcast();
  @override
  Stream<GpsPoint> get stream => _c.stream;
  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
}

class _Silent extends VoiceAnnouncer {
  @override
  Future<void> configure({required bool enabled}) async {}
  @override
  Future<void> speak(String text) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late ProviderContainer container;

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

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump();
    }
  }

  testWidgets('crop screen previews the kept distance and saves', (tester) async {
    final id = (await tester.runAsync(() async {
      final repo = ActivityRepository(db);
      final c = RunController(
          activities: repo, prs: PrRepository(db), voice: _Silent());
      final src = _Src();
      await c.start(src);
      for (final p in SimRoute(startLat: 12.97, startLon: 77.59)
          .straight(meters: 2000)) {
        src._c.add(p);
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
      return (await c.finish())!;
    }))!;

    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: CropActivityScreen(activityId: id),
      ),
    ));
    await settle(tester);

    String kept() =>
        tester.widget<Text>(find.byKey(const Key('crop-kept-distance'))).data!;
    final full = kept();
    expect(full, contains('2.0'));

    // Trim from the start: each tap removes ~10 s.
    for (var i = 0; i < 30; i++) {
      await tester.tap(find.byKey(const Key('trim-start-more')));
    }
    await tester.pump();
    expect(kept(), isNot(full));

    await tester.tap(find.byKey(const Key('save-crop')));
    await settle(tester);
    final row = await tester.runAsync(() => ActivityRepository(db).activityById(id));
    expect(row!.distanceMeters, lessThan(1500));
  });
}
