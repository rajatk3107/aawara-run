import 'dart:convert';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/presentation/screens/history_screen.dart';
import 'package:aawara_run/presentation/widgets/activity_feed_card.dart';
import 'package:aawara_run/presentation/widgets/route_map.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<ActivityRow> row(ActivitiesCompanion c) async {
    await db.into(db.activities).insert(c);
    return (db.select(
      db.activities,
    )..where((a) => a.id.equals(c.id.value))).getSingle();
  }

  ActivitiesCompanion activity(
    String id,
    String sport, {
    double meters = 0,
    int movingMs = 0,
    double pace = 0,
    double speed = 0,
    double climb = 0,
    int calories = 0,
    int? heart,
    double? weight,
    int? sets,
    int? reps,
    String? description,
    String name = 'Activity',
    int points = 0,
    bool manual = false,
  }) => ActivitiesCompanion.insert(
    id: id,
    name: Value(name),
    startedAt: DateTime(2026, 11, 27, 7, 39),
    sportType: Value(sport),
    distanceMeters: Value(meters),
    movingMs: Value(movingMs),
    elapsedMs: Value(movingMs),
    avgPaceSecondsPerKm: Value(pace),
    avgSpeedKmh: Value(speed),
    elevationGain: Value(climb),
    calories: Value(calories),
    avgHeartRate: Value(heart),
    totalWeightKg: Value(weight),
    totalSets: Value(sets),
    totalReps: Value(reps),
    description: Value(description),
    pointCount: Value(points),
    isManual: Value(manual),
  );

  group('feedStatsFor', () {
    Future<List<String>> stats(ActivitiesCompanion c) async => [
      for (final s in feedStatsFor(await row(c), useMiles: false)) '$s',
    ];

    test('a run shows distance, pace and time', () async {
      expect(
        await stats(
          activity(
            'r',
            'run',
            meters: 5060,
            movingMs: 2073000,
            pace: 410,
            climb: 12,
          ),
        ),
        ['Distance: 5.06 km', 'Pace: 6:50 /km', 'Time: 34m 33s'],
      );
    });

    test('a ride shows distance, climb and time', () async {
      expect(
        await stats(
          activity(
            'b',
            'ride',
            meters: 100300,
            movingMs: 14520000,
            speed: 24.9,
            climb: 325,
          ),
        ),
        ['Distance: 100.30 km', 'Elev Gain: 325 m', 'Time: 4h 2m'],
      );
    });

    test('a flat ride shows speed instead of climb', () async {
      expect(
        await stats(
          activity('b', 'ride', meters: 22430, movingMs: 3590000, speed: 22.5),
        ),
        ['Distance: 22.43 km', 'Speed: 22.5 km/h', 'Time: 59m 50s'],
      );
    });

    test('strength work shows time, volume and sets', () async {
      expect(
        await stats(
          activity(
            'w',
            'weight_training',
            movingMs: 3803000,
            weight: 3582.5,
            sets: 20,
            reps: 183,
            calories: 300,
          ),
        ),
        ['Time: 1h 3m', 'Volume: 3,582 kg', 'Sets: 20'],
      );
    });

    test('older imports get volume and sets from the Hevy log', () async {
      expect(
        await stats(
          activity(
            'h',
            'weight_training',
            movingMs: 3803000,
            description:
                'Logged with hevyapp.com\n\nDeadlift (Barbell)\n'
                'Set 1: 100 kg x 5\nSet 2: 120 kg x 2\n',
          ),
        ),
        ['Time: 1h 3m', 'Volume: 740 kg', 'Sets: 2'],
      );
    });

    test(
      'a session without distance shows time, heart rate, calories',
      () async {
        expect(
          await stats(
            activity(
              'y',
              'yoga',
              movingMs: 1800000,
              heart: 104,
              calories: 1210,
            ),
          ),
          ['Time: 30m 0s', 'Avg HR: 104 bpm', 'Calories: 1,210 Cal'],
        );
      },
    );

    test('a workout with nothing but time shows just time', () async {
      expect(await stats(activity('x', 'workout', movingMs: 2700000)), [
        'Time: 45m 0s',
      ]);
    });
  });

  group('feed card', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump();
      }
    }

    Future<void> addRoute(String id) async {
      final start = DateTime(2026, 11, 27, 7, 39);
      for (var i = 0; i < 30; i++) {
        await db
            .into(db.gpsPoints)
            .insert(
              GpsPointsCompanion.insert(
                activityId: id,
                sequence: i,
                lat: 12.97 + i * 0.0003,
                lon: 77.59 + (i % 7) * 0.0002,
                timestamp: start.add(Duration(seconds: i * 10)),
              ),
            );
      }
    }

    Future<void> show(
      WidgetTester tester, {
      required Future<Uint8List?> Function(String url) tiles,
    }) async {
      tester.view.physicalSize = const Size(1080, 2316);
      tester.view.devicePixelRatio = 2.8;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          tileCacheProvider.overrideWith((ref) async => null),
          tileFetcherProvider.overrideWithValue(tiles),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const HistoryScreen(),
          ),
        ),
      );
      await settle(tester);
    }

    testWidgets('a gym session shows its name, notes and numbers, no map', (
      tester,
    ) async {
      await tester.runAsync(
        () => row(
          activity(
            'gym',
            'weight_training',
            name: 'Morning workout',
            description: 'Logged with hevyapp.com\n\nBand Pullaparts',
            movingMs: 3803000,
            weight: 3582.5,
            sets: 20,
            manual: true,
          ),
        ),
      );
      await show(tester, tiles: (_) async => null);

      expect(find.text('Morning workout'), findsOneWidget);
      expect(find.byKey(const Key('feed-description')), findsOneWidget);
      expect(find.text('Weight Training'), findsOneWidget);
      expect(find.text('Volume'), findsOneWidget);
      expect(find.text('3,582'), findsOneWidget);
      expect(find.text('kg'), findsOneWidget);
      expect(find.text('Sets'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.byType(RouteMap), findsNothing);
      expect(find.byKey(const Key('feed-real-map')), findsNothing);
    });

    testWidgets('a run with a route shows a street map under it', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await row(
          activity(
            'run',
            'run',
            name: 'Morning Run',
            meters: 5060,
            movingMs: 2073000,
            pace: 410,
            points: 30,
          ),
        );
        await addRoute('run');
      });
      await show(tester, tiles: (_) async => Uint8List.fromList(_png));

      expect(find.text('Morning Run'), findsOneWidget);
      expect(find.text('Distance'), findsOneWidget);
      expect(find.byKey(const Key('feed-real-map')), findsOneWidget);
    });

    testWidgets('without tiles the route is drawn on its own', (tester) async {
      await tester.runAsync(() async {
        await row(
          activity(
            'run',
            'run',
            name: 'Morning Run',
            meters: 5060,
            movingMs: 2073000,
            pace: 410,
            points: 30,
          ),
        );
        await addRoute('run');
      });
      await show(tester, tiles: (_) async => null);

      expect(find.byKey(const Key('feed-drawn-map')), findsOneWidget);
      expect(find.byKey(const Key('feed-real-map')), findsNothing);
    });
  });
}
