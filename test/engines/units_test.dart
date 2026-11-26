import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/utils/formatters.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:aawara_run/domain/engines/splits_engine.dart';
import 'package:aawara_run/domain/models/distances.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';
import 'track_test.dart' show buildTrack;

void main() {
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
  const splits = SplitsEngine();

  group('Both split sets are always computed', () {
    test('a 5 km run yields km and mile splits from the same track', () {
      final track = buildTrack(sim.straight(meters: 5200));

      final km = splits.compute(track, unitMeters: 1000, unitLabel: 'km');
      final mi = splits.compute(
        track,
        unitMeters: Distances.mile,
        unitLabel: 'mi',
      );

      expect(km.where((s) => !s.isPartial).length, 5);
      expect(mi.where((s) => !s.isPartial).length, 3);
      // Both describe the same total distance.
      expect(km.last.endMeters, closeTo(mi.last.endMeters, 1));
    });

    test('mile splits are longer than km splits for the same run', () {
      final track = buildTrack(sim.straight(meters: 5000));
      final km = splits.compute(track, unitMeters: 1000, unitLabel: 'km');
      final mi = splits.compute(
        track,
        unitMeters: Distances.mile,
        unitLabel: 'mi',
      );

      expect(mi.first.distanceMeters, greaterThan(km.first.distanceMeters));
      expect(mi.first.distanceMeters, closeTo(1609.344, 1));
    });

    test('mile split pace converts correctly from the same effort', () {
      // 5:00/km == 8:03/mile (300 s x 1.609344 = 482.8 s).
      final track = buildTrack(
        sim.straight(meters: 3218.688, paceSecondsPerKm: 300),
      );
      final mi = splits.compute(
        track,
        unitMeters: Distances.mile,
        unitLabel: 'mi',
      );
      expect(mi.first.duration.inSeconds, closeTo(483, 8));
      // Stored pace is always per-km, so the formatter handles the unit.
      expect(mi.first.paceSecondsPerKm, closeTo(300, 8));
      expect(Fmt.pace(mi.first.paceSecondsPerKm, useMiles: true), '8:03');
      expect(Fmt.pace(mi.first.paceSecondsPerKm, useMiles: false), '5:00');
    });
  });

  group('Unit formatting', () {
    test('distance converts between km and miles', () {
      expect(Fmt.distance(1609.344, useMiles: false), '1.61');
      expect(Fmt.distance(1609.344, useMiles: true), '1.00');
      expect(Fmt.distance(5000, useMiles: true), '3.11');
    });

    test('pace converts between per-km and per-mile', () {
      expect(Fmt.pace(300, useMiles: false), '5:00');
      expect(Fmt.pace(300, useMiles: true), '8:03');
      expect(Fmt.pace(240, useMiles: true), '6:26');
    });

    test('unit labels follow the preference', () {
      expect(Fmt.unitLabel(useMiles: false), 'KM');
      expect(Fmt.unitLabel(useMiles: true), 'MI');
      expect(Fmt.unitLabelLower(useMiles: false), 'km');
      expect(Fmt.unitLabelLower(useMiles: true), 'mi');
    });
  });

  group('PR distances cover both units regardless of preference', () {
    test('the default ladder includes km and mile records', () {
      final labels = Distances.defaultPrDistances.map((d) => d.label).toList();
      expect(labels, contains('1K'));
      expect(labels, contains('1MI'));
      expect(labels, contains('2MI'));
      expect(labels, contains('5K'));
    });

    test('milestones include both km and mile thresholds', () {
      final labels = Distances.defaultMilestones.map((m) => m.label).toList();
      expect(labels, contains('1K'));
      expect(labels, contains('1MI'));
      expect(labels, contains('2MI'));
    });
  });

  group('Loop radius bounds', () {
    late AppDatabase db;
    late SettingsRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = SettingsRepository(db);
    });

    tearDown(() async => db.close());

    test('a 1 m radius persists', () async {
      await repo.save(const RunSettings(loopRadiusMeters: 1));
      final reloaded = await repo.load();
      expect(reloaded.loopRadiusMeters, 1);
    });

    test('fractional radii are preserved', () async {
      await repo.save(const RunSettings(loopRadiusMeters: 2.5));
      final reloaded = await repo.load();
      expect(reloaded.loopRadiusMeters, 2.5);
    });
  });
}
