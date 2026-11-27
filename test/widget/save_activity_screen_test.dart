import 'dart:async';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/gear_repository.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/presentation/app_shell.dart';
import 'package:aawara_run/presentation/app_tabs.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:aawara_run/presentation/screens/save_activity_screen.dart';
import 'package:aawara_run/presentation/screens/share_activity_screen.dart';
import 'package:aawara_run/presentation/share/share_card.dart';
import 'package:aawara_run/presentation/widgets/sport_picker_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';

class _Scripted implements LocationSource {
  _Scripted(this.points);
  final List<GpsPoint> points;
  final _c = StreamController<GpsPoint>.broadcast();
  @override
  Stream<GpsPoint> get stream => _c.stream;
  @override
  Future<void> start() async {
    for (final p in points) {
      _c.add(p);
    }
  }

  @override
  Future<void> stop() async {}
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

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump();
    }
  }

  RunController run() => container.read(runControllerProvider);

  /// Starts a short scripted run and presses Finish.
  Future<void> recordAndFinish(WidgetTester tester) async {
    await tester.runAsync(() async {
      await run().start(_Scripted(sim.straight(meters: 1500)));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    run().prepareToFinish();
  }

  /// Hosts [screen] on top of a blank page so back navigation has
  /// somewhere to go.
  Future<void> pumpOver(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => screen)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await settle(tester);
  }

  Future<void> cleanUpRun(WidgetTester tester) async {
    if (run().isRecording) await tester.runAsync(() => run().discard());
  }

  testWidgets('back from a new recording resumes the run', (tester) async {
    await recordAndFinish(tester);
    await pumpOver(tester, const SaveActivityScreen.newRecording());
    expect(run().isAwaitingSave, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(run().isRecording, isTrue);
    expect(run().isPaused, isFalse);
    expect(run().isAwaitingSave, isFalse);
    expect(find.text('open'), findsOneWidget);
    await cleanUpRun(tester);
  });

  testWidgets('discard needs the inline confirm', (tester) async {
    await recordAndFinish(tester);
    await pumpOver(tester, const SaveActivityScreen.newRecording());
    await tester.scrollUntilVisible(find.text('Discard activity'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Discard activity'));
    await tester.pump();
    expect(find.text('Permanently discard this activity?'), findsOneWidget);
    expect(run().isRecording, isTrue);
    await tester.ensureVisible(find.byKey(const Key('confirm-discard')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-discard')));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(run().isRecording, isFalse);
    expect(container.read(selectedTabProvider), AppTab.home);
    final saved = await tester.runAsync(() => ActivityRepository(db).allActivities());
    expect(saved, isEmpty);
  });

  testWidgets('save persists the chosen details', (tester) async {
    String? savedId;
    await recordAndFinish(tester);
    await pumpOver(
        tester, SaveActivityScreen.newRecording(onSaved: (id) => savedId = id));
    await tester.enterText(find.byKey(const Key('title-field')), 'Track session');
    await tester.tap(find.text('Workout'));
    await tester.pump();
    await tester.scrollUntilVisible(find.byKey(const Key('effort-7')), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('effort-7')));
    await tester.pump();
    await tester.scrollUntilVisible(find.byKey(const Key('notes-field')), 200, scrollable: find.byType(Scrollable).first);
    await tester.enterText(find.byKey(const Key('notes-field')), 'felt good');
    await tester.scrollUntilVisible(find.byKey(const Key('save-button')), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('save-button')));
    await settle(tester);
    expect(savedId, isNotNull);
    expect(run().isRecording, isFalse);
    final d = (await tester.runAsync(
        () => ActivityRepository(db).detailsFor(savedId!)))!;
    expect(d.name, 'Track session');
    expect(d.tag, ActivityTag.workout);
    expect(d.perceivedEffort, 7);
    expect(d.privateNotes, 'felt good');
  });

  testWidgets('the default shoe is preselected for a new recording',
      (tester) async {
    await tester.runAsync(() =>
        GearRepository(db).addShoe(name: 'Racers', makeDefault: true));
    await recordAndFinish(tester);
    await pumpOver(tester, const SaveActivityScreen.newRecording());
    await tester.scrollUntilVisible(find.text('Racers'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Racers'), findsOneWidget);
    await cleanUpRun(tester);
  });

  testWidgets('edit mode loads the activity and saves changes', (tester) async {
    final id = (await tester.runAsync(() => ActivityRepository(db).saveManual(
          details:
              const ActivityDetails(name: 'Old name', sport: SportType.run),
          startedAt: DateTime(2026, 11, 20, 7),
          duration: const Duration(minutes: 30),
          distanceMeters: 5000,
        )))!;
    await pumpOver(tester, SaveActivityScreen.edit(activityId: id));
    expect(find.text('Old name'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('title-field')), 'New name');
    await tester.scrollUntilVisible(find.text('Save changes'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    final d = (await tester.runAsync(() => ActivityRepository(db).detailsFor(id)))!;
    expect(d.name, 'New name');
  });

  testWidgets('sport picker search filters to matching sports', (tester) async {
    SportType? picked;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => picked = await showSportPicker(context),
            child: const Text('pick'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('sport-search')), 'rid');
    await tester.pump();
    expect(find.text('Ride'), findsOneWidget);
    expect(find.text('Mountain Bike Ride'), findsOneWidget);
    expect(find.text('Yoga'), findsNothing);
    await tester.tap(find.text('Ride'));
    await tester.pumpAndSettle();
    expect(picked, SportType.ride);
  });

  testWidgets('the activity page has an Edit button that opens the editor',
      (tester) async {
    final id = (await tester.runAsync(() => ActivityRepository(db).saveManual(
          details: const ActivityDetails(name: 'Gym day', sport: SportType.workout),
          startedAt: DateTime(2026, 11, 20, 18),
          duration: const Duration(minutes: 40),
        )))!;
    await pumpOver(tester, ActivityDetailScreen(activityId: id));
    await tester.tap(find.byTooltip('Edit activity'));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(find.byType(SaveActivityScreen), findsOneWidget);
    expect(find.text('Gym day'), findsWidgets);
  });

  testWidgets('the activity page has a Share button that opens the composer',
      (tester) async {
    final id = (await tester.runAsync(() => ActivityRepository(db).saveManual(
          details: const ActivityDetails(name: 'Treadmill', sport: SportType.run),
          startedAt: DateTime(2026, 11, 20, 18),
          duration: const Duration(minutes: 30),
          distanceMeters: 5000,
        )))!;
    await pumpOver(tester, ActivityDetailScreen(activityId: id));
    await tester.tap(find.byTooltip('Share'));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(find.byType(ShareActivityScreen), findsOneWidget);
    expect(find.byType(ShareCard), findsOneWidget);
  });
}
