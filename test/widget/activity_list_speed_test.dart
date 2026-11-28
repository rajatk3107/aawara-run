import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/presentation/screens/history_screen.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
      ],
    );
  });
  tearDown(() async {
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

  testWidgets('rides show speed in the list; runs show pace', (tester) async {
    await tester.runAsync(() async {
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'ride',
              name: const Value('Morning Ride'),
              startedAt: DateTime(2026, 11, 20, 6),
              distanceMeters: const Value(22430),
              movingMs: const Value(3590000),
              avgPaceSecondsPerKm: const Value(160),
              avgSpeedKmh: const Value(22.5),
              sportType: const Value('ride'),
            ),
          );
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              id: 'run',
              name: const Value('Morning Run'),
              startedAt: DateTime(2026, 11, 21, 6),
              distanceMeters: const Value(5000),
              movingMs: const Value(1800000),
              avgPaceSecondsPerKm: const Value(360),
              avgSpeedKmh: const Value(10),
              sportType: const Value('run'),
            ),
          );
    });
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark(), home: const HistoryScreen()),
      ),
    );
    await settle(tester);
    expect(find.text('22.5'), findsOneWidget);
    expect(find.text('km/h'), findsOneWidget);
    expect(find.text('2:40'), findsNothing); // no pace for the ride
    expect(find.text('6:00'), findsOneWidget); // the run keeps its pace
  });
}
