import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/domain/models/activity.dart';
import 'package:aawara_run/presentation/screens/activity_detail_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Lap lap(
  int i,
  double meters,
  int seconds, {
  String? label,
  String? kind,
  double? fast,
  double? slow,
}) => Lap(
  index: i,
  startTime: DateTime(2026, 11, 20, 7),
  endTime: DateTime(2026, 11, 20, 7).add(Duration(seconds: seconds)),
  startMeters: 0,
  endMeters: meters,
  startLat: 0,
  startLon: 0,
  endLat: 0,
  endLon: 0,
  duration: Duration(seconds: seconds),
  elevationGain: 0,
  label: label,
  kind: kind,
  targetFast: fast,
  targetSlow: slow,
);

void main() {
  test('a lap is on target, fast or slow against its pace target', () {
    // 400 m in 96 s = 240 s/km.
    expect(lapVerdict(lap(1, 400, 96, fast: 235, slow: 245)), 'On target');
    expect(lapVerdict(lap(1, 400, 90, fast: 235, slow: 245)), 'Fast');
    expect(lapVerdict(lap(1, 400, 104, fast: 235, slow: 245)), 'Slow');
    expect(lapVerdict(lap(1, 400, 96)), isNull);
  });

  testWidgets('a workout shows each step with its verdict', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'w1',
              name: const Value('Intervals'),
              startedAt: DateTime(2026, 11, 20, 7),
              distanceMeters: const Value(3000),
            ),
          );
      final laps = [
        lap(1, 1800, 600, label: 'Warm-up', kind: 'warmup'),
        lap(
          2,
          400,
          96,
          label: 'Rep 1 of 2 · 400 m',
          kind: 'work',
          fast: 235,
          slow: 245,
        ),
        lap(
          3,
          400,
          104,
          label: 'Rep 2 of 2 · 400 m',
          kind: 'work',
          fast: 235,
          slow: 245,
        ),
      ];
      for (final l in laps) {
        await db
            .into(db.laps)
            .insert(
              LapsCompanion.insert(
                activityId: 'w1',
                index: l.index,
                startTime: l.startTime,
                endTime: l.endTime,
                startMeters: l.startMeters,
                endMeters: l.endMeters,
                startLat: 0,
                startLon: 0,
                endLat: 0,
                endLon: 0,
                durationMs: l.duration.inMilliseconds,
                label: Value(l.label),
                kind: Value(l.kind),
                targetFast: Value(l.targetFast),
                targetSlow: Value(l.targetSlow),
              ),
            );
      }
    });
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const ActivityDetailScreen(activityId: 'w1'),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
    final reps = find.text('Rep 2 of 2 · 400 m');
    await tester.scrollUntilVisible(
      reps,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('WORKOUT (3 STEPS)'), findsOneWidget);
    expect(find.text('On target'), findsOneWidget);
    expect(find.text('Slow'), findsOneWidget);
  });
}
