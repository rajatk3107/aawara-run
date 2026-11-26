import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/presentation/screens/settings_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async => db.close());

  Widget app() => ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          settingsRepositoryProvider
              .overrideWithValue(SettingsRepository(db)),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      );

  group('Loop radius slider bounds', () {
    testWidgets('minimum is 1 m, not 10 m', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.min, 1);
      expect(slider.max, 60);
    });

    testWidgets('dragging to the far left yields 1 m', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      final sliderFinder = find.byType(Slider);
      final slider = tester.widget<Slider>(sliderFinder);
      slider.onChanged!(1);
      await tester.pumpAndSettle();

      final updated = tester.widget<Slider>(find.byType(Slider));
      expect(updated.value, 1);
      // The label reflects the new value.
      expect(find.text('1m'), findsOneWidget);
    });

    testWidgets('a 1 m radius persists to the database', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      final slider = tester.widget<Slider>(find.byType(Slider));
      slider.onChanged!(1);
      await tester.pumpAndSettle();

      final saved = await SettingsRepository(db).load();
      expect(saved.loopRadiusMeters, 1);
    });

    testWidgets('the default radius is 20 m', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.value, 20);
      expect(find.text('20m'), findsOneWidget);
    });
  });
}
