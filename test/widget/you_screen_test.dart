import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/gear_repository.dart';
import 'package:aawara_run/data/repositories/profile_repository.dart';
import 'package:aawara_run/presentation/screens/profile_edit_screen.dart';
import 'package:aawara_run/presentation/screens/you_screen.dart';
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
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      tileCacheProvider.overrideWith((ref) async => null),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> addRun(WidgetTester tester, String id,
      {double meters = 5000, String? gearId}) {
    return tester.runAsync(() => db.into(db.activities).insert(
          ActivitiesCompanion.insert(
            id: id,
            name: Value('Run $id'),
            startedAt: DateTime(2026, 11, 1, 7),
            distanceMeters: Value(meters),
            gearId: Value(gearId),
          ),
        ));
  }

  /// Lets database queries finish on the real event loop, then rebuilds.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
    }
  }

  Future<void> pumpYou(WidgetTester tester, {Widget? home}) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: home ?? const YouScreen()),
      ),
    ));
    await settle(tester);
  }

  testWidgets('header shows name, activity count and total distance',
      (tester) async {
    await addRun(tester, 'a');
    await addRun(tester, 'b');
    await pumpYou(tester);
    expect(find.text('Runner'), findsOneWidget);
    expect(find.textContaining('2 activities'), findsOneWidget);
    expect(find.textContaining('10.0 km'), findsOneWidget);
  });

  testWidgets('avatar falls back to initials when the photo file is missing',
      (tester) async {
    await tester.runAsync(() => ProfileRepository(db).save(const Profile(
        displayName: 'Rajat Kumar', photoPath: '/definitely/not/here.jpg')));
    await pumpYou(tester);
    expect(find.text('RK'), findsOneWidget);
  });

  testWidgets('Activities and Shoes segments switch content', (tester) async {
    await addRun(tester, 'a');
    await pumpYou(tester);
    expect(find.text('Run a'), findsOneWidget);
    await tester.tap(find.text('Shoes'));
    await settle(tester);
    expect(find.text('Add shoe'), findsOneWidget);
    expect(find.text('Run a'), findsNothing);
    await tester.tap(find.text('Activities'));
    await settle(tester);
    expect(find.text('Run a'), findsOneWidget);
  });

  testWidgets('a shoe past its alert distance shows "Replace soon"',
      (tester) async {
    final shoeId = await tester.runAsync(() => GearRepository(db)
        .addShoe(name: 'Pegasus', alertMeters: 1000));
    await addRun(tester, 'a', gearId: shoeId);
    await pumpYou(tester);
    await tester.tap(find.text('Shoes'));
    await settle(tester);
    expect(find.text('Pegasus'), findsOneWidget);
    expect(find.text('Replace soon'), findsOneWidget);
  });

  testWidgets('saving only a weight keeps the default name (no name error)',
      (tester) async {
    await pumpYou(tester, home: const ProfileEditScreen());
    await tester.enterText(find.byKey(const Key('weight-field')), '70');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Enter your name'), findsNothing);
    final saved = await tester.runAsync(() => ProfileRepository(db).load());
    expect(saved!.displayName, 'Runner');
    expect(saved.weightKg, 70);
  });

  testWidgets('profile edit shows an error for weight 15 and does not save',
      (tester) async {
    await pumpYou(tester, home: const ProfileEditScreen());
    await tester.enterText(find.byKey(const Key('weight-field')), '15');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Enter a weight between 20 and 300 kg'), findsOneWidget);
    final saved = await tester.runAsync(() => ProfileRepository(db).load());
    expect(saved!.weightKg, isNull);
  });
}
