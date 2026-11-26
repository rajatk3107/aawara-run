import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/gear_repository.dart';
import 'package:aawara_run/data/repositories/profile_repository.dart';
import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  late GearRepository gear;
  late ProfileRepository profiles;

  Future<void> addActivity(String id,
      {double meters = 5000, String? gearId}) async {
    await db.into(db.activities).insert(
          ActivitiesCompanion.insert(
            id: id,
            startedAt: DateTime(2026, 11, 1, 7),
            distanceMeters: Value(meters),
            gearId: Value(gearId),
          ),
        );
  }

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    gear = GearRepository(db);
    profiles = ProfileRepository(db);
  });

  tearDown(() => db.close());

  group('activity details', () {
    test('updateDetails persists every field and detailsFor reads it back',
        () async {
      await addActivity('a1');
      final shoeId = await gear.addShoe(name: 'Pegasus');
      await activities.updateDetails(
        'a1',
        ActivityDetails(
          name: 'Hill reps',
          sport: SportType.trailRun,
          description: 'windy',
          privateNotes: 'legs heavy',
          tag: ActivityTag.race,
          perceivedEffort: 8,
          gearId: shoeId,
          hideStartMeters: 200,
          hideEndMeters: 150,
        ),
      );
      final d = (await activities.detailsFor('a1'))!;
      expect(d.name, 'Hill reps');
      expect(d.sport, SportType.trailRun);
      expect(d.description, 'windy');
      expect(d.privateNotes, 'legs heavy');
      expect(d.tag, ActivityTag.race);
      expect(d.perceivedEffort, 8);
      expect(d.gearId, shoeId);
      expect(d.hideStartMeters, 200);
      expect(d.hideEndMeters, 150);
    });

    test('detailsFor an unknown id is null', () async {
      expect(await activities.detailsFor('missing'), isNull);
    });

    test('updateDetails rejects effort 11 and leaves the row unchanged',
        () async {
      await addActivity('a1');
      await expectLater(
        activities.updateDetails(
          'a1',
          const ActivityDetails(
              name: 'X', sport: SportType.run, perceivedEffort: 11),
        ),
        throwsArgumentError,
      );
      final d = (await activities.detailsFor('a1'))!;
      expect(d.name, 'Run');
      expect(d.perceivedEffort, isNull);
    });
  });

  group('gear', () {
    test('shoe total = starting distance + runs using it', () async {
      final id = await gear.addShoe(name: 'Pegasus', startingMeters: 100000);
      await addActivity('a1', gearId: id);
      await addActivity('a2', gearId: id);
      await addActivity('a3'); // different shoe / none
      final shoes = await gear.watchShoes().first;
      expect(shoes.single.totalMeters, 110000);
      expect(shoes.single.alertReached, isFalse);
    });

    test('alertReached flips at the alert distance', () async {
      final id = await gear.addShoe(
          name: 'Pegasus', startingMeters: 100000, alertMeters: 105000);
      await addActivity('a1', gearId: id);
      final shoes = await gear.watchShoes().first;
      expect(shoes.single.alertReached, isTrue);
    });

    test('setDefault leaves exactly one default; defaultShoe skips retired',
        () async {
      final a = await gear.addShoe(name: 'A', makeDefault: true);
      final b = await gear.addShoe(name: 'B');
      await gear.setDefault(b);
      final all = await db.select(db.gear).get();
      expect(all.where((g) => g.isDefault).map((g) => g.id), [b]);
      expect((await gear.defaultShoe())!.id, b);
      await gear.retire(b);
      expect(await gear.defaultShoe(), isNull);
      expect((await gear.watchShoes().first).map((s) => s.gear.id), [a]);
      expect(
        (await gear.watchShoes(includeRetired: true).first).length,
        2,
      );
      await gear.unretire(b);
      expect((await gear.defaultShoe())!.id, b);
    });

    test('deleting a shoe keeps its activities and clears their gearId',
        () async {
      final id = await gear.addShoe(name: 'Old');
      await addActivity('a1', gearId: id);
      await gear.delete(id);
      final row = await activities.activityById('a1');
      expect(row, isNotNull);
      expect(row!.gearId, isNull);
      expect(await db.select(db.gear).get(), isEmpty);
    });
  });

  group('profile', () {
    test('defaults to Runner and round-trips name, photo and weight',
        () async {
      expect((await profiles.load()).displayName, 'Runner');
      await profiles.save(const Profile(
          displayName: 'Rajat', photoPath: '/p/a.jpg', weightKg: 73));
      final p = await profiles.load();
      expect(p.displayName, 'Rajat');
      expect(p.photoPath, '/p/a.jpg');
      expect(p.weightKg, 73);
    });

    test('save rejects weight 15 and a blank name', () async {
      expect(
          () => profiles.save(const Profile(displayName: 'A', weightKg: 15)),
          throwsArgumentError);
      expect(() => profiles.save(const Profile(displayName: '  ')),
          throwsArgumentError);
    });

    test('clearing photo and weight persists as null', () async {
      await profiles.save(const Profile(
          displayName: 'Rajat', photoPath: '/p/a.jpg', weightKg: 73));
      await profiles.save(const Profile(displayName: 'Rajat'));
      final p = await profiles.load();
      expect(p.photoPath, isNull);
      expect(p.weightKg, isNull);
    });
  });
}
