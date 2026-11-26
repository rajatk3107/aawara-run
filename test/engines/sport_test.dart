import 'package:aawara_run/domain/models/activity_details.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SportType', () {
    test('every sport round-trips through its id', () {
      for (final s in SportType.values) {
        expect(SportType.fromId(s.id), s);
      }
    });

    test('unknown or null id falls back to run', () {
      expect(SportType.fromId('kitesurf'), SportType.run);
      expect(SportType.fromId(null), SportType.run);
    });

    test('only run and trail run count toward run records', () {
      expect(
        SportType.values.where((s) => s.countsTowardRunRecords).toList(),
        [SportType.run, SportType.trailRun],
      );
    });

    test('cycling shows speed, running shows pace', () {
      expect(SportType.ride.showsSpeed, isTrue);
      expect(SportType.gravelRide.showsSpeed, isTrue);
      expect(SportType.run.showsSpeed, isFalse);
    });

    test('gps types exclude gym sports', () {
      expect(SportType.gpsTypes, isNot(contains(SportType.weightTraining)));
      expect(SportType.gpsTypes, contains(SportType.hike));
      expect(SportType.gpsTypes, contains(SportType.ride));
    });

    test('ids are unique', () {
      final ids = SportType.values.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
    });
  });

  group('ActivityTag', () {
    test('tag ids round-trip and unknown is null', () {
      for (final t in ActivityTag.values) {
        expect(ActivityTag.fromId(t.id), t);
      }
      expect(ActivityTag.fromId('nope'), isNull);
      expect(ActivityTag.fromId(null), isNull);
    });
  });

  group('ActivityDetails.validate', () {
    const base = ActivityDetails(name: 'Run', sport: SportType.run);

    test('rejects effort outside 1..10', () {
      expect(() => base.copyWith(perceivedEffort: 0).validate(),
          throwsArgumentError);
      expect(() => base.copyWith(perceivedEffort: 11).validate(),
          throwsArgumentError);
    });

    test('rejects hide distances outside 0..1000 m', () {
      expect(() => base.copyWith(hideStartMeters: 1200).validate(),
          throwsArgumentError);
      expect(() => base.copyWith(hideEndMeters: -1).validate(),
          throwsArgumentError);
    });

    test('accepts valid values', () {
      base
          .copyWith(perceivedEffort: 7, hideStartMeters: 200, hideEndMeters: 0)
          .validate();
      base.validate();
    });

    test('copyWith can clear nullable fields explicitly', () {
      final withTag = base.copyWith(tag: ActivityTag.race, perceivedEffort: 5);
      final cleared = withTag.copyWith(clearTag: true, clearEffort: true);
      expect(cleared.tag, isNull);
      expect(cleared.perceivedEffort, isNull);
    });
  });
}
