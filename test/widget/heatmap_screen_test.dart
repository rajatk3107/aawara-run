import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/presentation/app_shell.dart';
import 'package:aawara_run/presentation/app_tabs.dart';
import 'package:aawara_run/presentation/screens/heatmap_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      // No tiles in tests.
      tileCacheProvider.overrideWith((ref) async => null),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  testWidgets('shows the empty state and jumps to Record with no activities',
      (tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: HeatmapScreen()),
      ),
    ));
    // Let the database query complete on the real event loop.
    await tester.runAsync(
        () => container.read(heatmapTracksProvider.future));
    await tester.pump();

    expect(find.text('Your runs will light up this map'), findsOneWidget);
    await tester.tap(find.text('Start a run'));
    await tester.pump();
    expect(container.read(selectedTabProvider), AppTab.record);
  });
}
