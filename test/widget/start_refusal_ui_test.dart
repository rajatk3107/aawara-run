import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/location/device_location_source.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/presentation/screens/run_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _DeniedSource extends DeviceLocationSource {
  @override
  Future<bool> ensurePermission() async => false;

  @override
  Future<bool> locationServicesEnabled() async => true;

  @override
  Future<void> start() async {}
}

class _ServicesOffSource extends DeviceLocationSource {
  @override
  Future<bool> ensurePermission() async => false;

  @override
  Future<bool> locationServicesEnabled() async => false;

  @override
  Future<void> start() async {}
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() async => db.close());

  Widget app(DeviceLocationSource Function() factory) => ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          activityRepositoryProvider.overrideWithValue(ActivityRepository(db)),
          prRepositoryProvider.overrideWithValue(PrRepository(db)),
          settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
          locationSourceFactoryProvider.overrideWithValue(factory),
        ],
        // RunScreen lives inside AppShell's Scaffold in the real app; the
        // messenger needs one to host the snackbar.
        child: const MaterialApp(home: Scaffold(body: RunScreen())),
      );

  group('Start refusal is explained', () {
    testWidgets('denied permission shows a message and does not record',
        (tester) async {
      await tester.pumpWidget(app(_DeniedSource.new));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('START RUN'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.textContaining('Location permission is required'), findsOneWidget);
      // Still idle: no fake run was started.
      expect(find.text('READY'), findsOneWidget);
    });

    testWidgets('services off shows a distinct message', (tester) async {
      await tester.pumpWidget(app(_ServicesOffSource.new));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('START RUN'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('Location services are turned off'), findsOneWidget);
      expect(find.text('READY'), findsOneWidget);
    });
  });
}
