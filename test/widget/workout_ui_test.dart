import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/core/utils/formatters.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/location/device_location_source.dart';
import 'package:aawara_run/data/repositories/workout_repository.dart';
import 'package:aawara_run/domain/engines/fitness.dart';
import 'package:aawara_run/domain/models/effort_sample.dart';
import 'package:aawara_run/domain/models/workout.dart';
import 'package:aawara_run/presentation/screens/run_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Silent extends DeviceLocationSource {
  @override
  Future<bool> ensurePermission() async => true;
  @override
  Future<bool> locationServicesEnabled() async => true;
  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
}

final _fitness = Fitness.estimate([
  EffortSample(
    meters: 5000,
    time: const Duration(minutes: 25),
    date: DateTime(2026, 11, 20),
    activityId: 'a',
  ),
], now: DateTime(2026, 11, 28))!;

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        locationSourceFactoryProvider.overrideWithValue(_Silent.new),
        fitnessSnapshotProvider.overrideWith((ref) async => _fitness),
      ],
    );
  });
  tearDown(() async {
    final run = container.read(runControllerProvider);
    if (run.isRecording) await run.discard();
    container.dispose();
    await db.close();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(body: RunScreen()),
        ),
      ),
    );
    await settle(tester);
  }

  /// Stops the run's clock before the tree is torn down.
  Future<void> stopRun(WidgetTester tester) async {
    await tester.runAsync(
      () => container.read(runControllerProvider).discard(),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> pickWorkout(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(const Key('workout-chip')));
    await tester.pumpAndSettle();
    final item = find.byKey(Key(key));
    await tester.scrollUntilVisible(
      item,
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(item);
    await tester.pumpAndSettle();
    await tester.tap(item);
    await tester.pumpAndSettle();
  }

  testWidgets('a picked workout starts with the run and can be skipped', (
    tester,
  ) async {
    await pump(tester);
    await pickWorkout(tester, 'workout-intervals-6x400');
    expect(find.text('Intervals 6 × 400 m'), findsOneWidget);
    await tester.tap(find.byKey(const Key('start-button')));
    await settle(tester);
    final banner = find.byKey(const Key('workout-banner'));
    expect(banner, findsOneWidget);
    expect(
      find.descendant(of: banner, matching: find.text('Warm-up')),
      findsOneWidget,
    );
    final easy = _fitness.paces.easy;
    expect(
      find.descendant(
        of: banner,
        matching: find.text(
          'Target ${Fmt.pace(easy.$1)}–${Fmt.pace(easy.$2)} /km',
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('workout-skip')));
    await tester.pump();
    expect(
      find.descendant(of: banner, matching: find.text('Rep 1 of 6')),
      findsOneWidget,
    );
    await stopRun(tester);
  });

  testWidgets('a free run has no workout banner', (tester) async {
    await pump(tester);
    expect(find.text('Free run'), findsOneWidget);
    await tester.tap(find.byKey(const Key('start-button')));
    await settle(tester);
    expect(find.byKey(const Key('workout-banner')), findsNothing);
    await stopRun(tester);
  });

  testWidgets('a custom workout is built, saved and offered', (tester) async {
    await pump(tester);
    await pickWorkout(tester, 'workout-new');
    await tester.enterText(find.byKey(const Key('builder-name')), 'Hill 8s');
    await tester.tap(find.byKey(const Key('builder-reps-plus')));
    await tester.tap(find.byKey(const Key('builder-reps-plus')));
    await tester.enterText(find.byKey(const Key('builder-work-amount')), '300');
    await tester.enterText(find.byKey(const Key('builder-recover')), '60');
    await tester.tap(find.byKey(const Key('builder-pace-repetition')));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('builder-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('builder-save')));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('Hill 8s'), findsOneWidget, reason: 'now selected');

    final saved = (await tester.runAsync(() => WorkoutRepository(db).load()))!;
    final w = saved.single;
    expect(w.name, 'Hill 8s');
    expect(w.reps, 8);
    expect(w.repeat.first.meters, 300);
    expect(w.repeat.first.pace, PaceKind.repetition);
    expect(w.repeat.last.time, const Duration(seconds: 60));
  });
}
