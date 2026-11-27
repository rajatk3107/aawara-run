import 'dart:async';
import 'dart:io';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/presentation/screens/save_activity_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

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
  late Directory root;
  late PhotoRepository photos;
  late ProviderContainer container;
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
  var picks = 0;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    root = Directory.systemTemp.createTempSync('save-photos');
    final docs = Directory(p.join(root.path, 'docs'))..createSync();
    photos = PhotoRepository(db, docsDir: () async => docs);
    picks = 0;
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tileCacheProvider.overrideWith((ref) async => null),
        photoRepositoryProvider.overrideWithValue(photos),
        photoSourceProvider.overrideWithValue(
          (source) async => [
            for (var i = 0; i < 2; i++)
              (File(
                p.join(root.path, 'pick${picks++}.jpg'),
              )..writeAsBytesSync([i])).path,
          ],
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> pumpOver(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => screen)),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await settle(tester);
  }

  Future<String> manual() => ActivityRepository(db).saveManual(
    details: const ActivityDetails(name: 'Easy', sport: SportType.run),
    startedAt: DateTime(2026, 11, 20, 7),
    duration: const Duration(minutes: 30),
    distanceMeters: 5000,
  );

  Future<String> seedPhoto(String name) async =>
      (File(p.join(root.path, name))..writeAsBytesSync([9])).path;

  Future<void> addFromGallery(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('add-photos')));
    await tester.tap(find.byKey(const Key('add-photos')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photo-gallery')));
    await tester.pumpAndSettle();
    await settle(tester);
  }

  Future<void> tapSave(WidgetTester tester, String label) async {
    await tester.scrollUntilVisible(
      find.text(label),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(label));
    await settle(tester);
  }

  testWidgets('edit shows existing photos and Save adds the new ones', (
    tester,
  ) async {
    final id = (await tester.runAsync(() async {
      final id = await manual();
      await photos.addPhotos(id, [await seedPhoto('a.jpg')]);
      return id;
    }))!;
    await pumpOver(tester, SaveActivityScreen.edit(activityId: id));
    expect(find.byKey(const Key('photo-thumb-0')), findsOneWidget);
    await addFromGallery(tester);
    expect(find.byKey(const Key('photo-thumb-2')), findsOneWidget);
    await tapSave(tester, 'Save changes');
    final stored = await tester.runAsync(() => photos.photosFor(id));
    expect(stored, hasLength(3));
  });

  testWidgets('a removed photo is deleted on Save', (tester) async {
    final (id, first) = (await tester.runAsync(() async {
      final id = await manual();
      final added = await photos.addPhotos(id, [
        await seedPhoto('a.jpg'),
        await seedPhoto('b.jpg'),
      ]);
      return (id, added.first);
    }))!;
    await pumpOver(tester, SaveActivityScreen.edit(activityId: id));
    await tester.tap(find.byKey(const Key('photo-remove-0')));
    await tester.pump();
    expect(find.byKey(const Key('photo-thumb-1')), findsNothing);
    await tapSave(tester, 'Save changes');
    final stored = (await tester.runAsync(() => photos.photosFor(id)))!;
    expect(stored, hasLength(1));
    expect(File(first.path).existsSync(), isFalse);
  });

  testWidgets('backing out of edit changes no photos', (tester) async {
    final id = (await tester.runAsync(() async {
      final id = await manual();
      await photos.addPhotos(id, [await seedPhoto('a.jpg')]);
      return id;
    }))!;
    await pumpOver(tester, SaveActivityScreen.edit(activityId: id));
    await addFromGallery(tester);
    await tester.tap(find.byKey(const Key('photo-remove-0')));
    await tester.pump();
    await tester.pageBack();
    await settle(tester);
    expect(await tester.runAsync(() => photos.photosFor(id)), hasLength(1));
  });

  testWidgets('a new recording saves the photos picked on Save', (
    tester,
  ) async {
    String? savedId;
    final RunController run = container.read(runControllerProvider);
    await tester.runAsync(() async {
      await run.start(_Scripted(sim.straight(meters: 1500)));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    run.prepareToFinish();
    await pumpOver(
      tester,
      SaveActivityScreen.newRecording(onSaved: (id) => savedId = id),
    );
    await addFromGallery(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('save-button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('save-button')));
    for (var i = 0; i < 100 && savedId == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(savedId, isNotNull);
    expect(
      await tester.runAsync(() => photos.photosFor(savedId!)),
      hasLength(2),
    );
  });
}
