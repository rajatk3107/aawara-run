import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/milestone_engine.dart';
import 'package:aawara_run/domain/engines/pr_engine.dart';
import 'package:aawara_run/domain/engines/splits_engine.dart';
import 'package:aawara_run/domain/engines/track_builder.dart';
import 'package:aawara_run/domain/models/distances.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';
import 'track_test.dart' show buildTrack;

void main() {
  const lat = 12.9716;
  const lon = 77.5946;
  final sim = SimRoute(startLat: lat, startLon: lon);
  const splits = SplitsEngine();

  group('Splits — kilometres', () {
    test('5 km run produces 5 complete km splits', () {
      final track = buildTrack(sim.straight(meters: 5000));
      final result = splits.compute(track, unitMeters: 1000, unitLabel: 'km');
      expect(result.length, 5);
      expect(result.every((s) => !s.isPartial), isTrue);
      expect(result.first.startMeters, 0);
      expect(result.last.endMeters, closeTo(5000, 1));
    });

    test('each km split is ~300 s at 5:00/km', () {
      final track = buildTrack(
        sim.straight(meters: 5000, paceSecondsPerKm: 300),
      );
      final result = splits.compute(track, unitMeters: 1000, unitLabel: 'km');
      for (final s in result) {
        expect(s.duration.inSeconds, closeTo(300, 6));
        expect(s.paceSecondsPerKm, closeTo(300, 8));
      }
    });

    test('10 km run produces 10 splits with correct boundaries', () {
      final track = buildTrack(sim.straight(meters: 10000));
      final result = splits.compute(track, unitMeters: 1000, unitLabel: 'km');
      expect(result.length, 10);
      for (var i = 0; i < result.length; i++) {
        expect(result[i].index, i + 1);
        expect(result[i].startMeters, closeTo(i * 1000, 1));
        expect(result[i].endMeters, closeTo((i + 1) * 1000, 1));
      }
    });

    test('partial trailing split is flagged', () {
      final track = buildTrack(sim.straight(meters: 2500));
      final result = splits.compute(track, unitMeters: 1000, unitLabel: 'km');
      expect(result.length, 3);
      expect(result[0].isPartial, isFalse);
      expect(result[1].isPartial, isFalse);
      expect(result[2].isPartial, isTrue);
      expect(result[2].distanceMeters, closeTo(500, 15));
    });

    test('fastest and slowest split indices are identified', () {
      // Build a run that starts fast and fades.
      final points = <GpsPoint>[];
      final start = DateTime(2026, 1, 1, 8);
      var t = 0;
      var distance = 0.0;
      while (distance < 3100) {
        // 4:00, then 5:00, then 6:00 — three distinct split paces.
        final pace = distance < 1000
            ? 240.0
            : distance < 2000
                ? 300.0
                : 360.0;
        final speed = 1000.0 / pace;
        final (la, lo) = Geo.offset(lat, lon, distance, 0);
        points.add(
          GpsPoint(
            lat: la,
            lon: lo,
            timestamp: start.add(Duration(seconds: t)),
            accuracy: 4,
            speed: speed,
          ),
        );
        t += 1;
        distance += speed;
      }
      final track = buildTrack(points);
      final result = splits.compute(track, unitMeters: 1000, unitLabel: 'km');
      expect(splits.fastestIndex(result), 1);
      expect(splits.slowestIndex(result), 3);
    });
  });

  group('Splits — miles', () {
    test('5 km run produces 3 mile splits with a partial', () {
      final track = buildTrack(sim.straight(meters: 5000));
      final result = splits.compute(
        track,
        unitMeters: Distances.mile,
        unitLabel: 'mi',
      );
      expect(result.length, 4);
      expect(result[0].isPartial, isFalse);
      expect(result[1].isPartial, isFalse);
      expect(result[2].isPartial, isFalse);
      expect(result[3].isPartial, isTrue);
      expect(result[0].endMeters, closeTo(1609.344, 1));
    });

    test('mile split duration matches mile pace', () {
      final track = buildTrack(
        sim.straight(meters: 3218.688, paceSecondsPerKm: 300),
      );
      final result = splits.compute(
        track,
        unitMeters: Distances.mile,
        unitLabel: 'mi',
      );
      // 1 mile at 5:00/km = 482.8 s
      expect(result.first.duration.inSeconds, closeTo(483, 8));
    });
  });

  group('Milestones', () {
    test('fires 1K, 1MI, 2K, 3K, 2MI, 5K in order for a 5 km run', () {
      // Slightly over 5 km so the 5K threshold is unambiguously crossed.
      final track = buildTrack(sim.straight(meters: 5100));
      final engine = MilestoneEngine();
      final fired = engine.update(track);
      final labels = fired.map((m) => m.label).toList();
      expect(labels, containsAll(['1K', '1MI', '2K', '3K', '2MI', '5K']));
      // Ordered by distance.
      for (var i = 1; i < fired.length; i++) {
        expect(fired[i].meters, greaterThan(fired[i - 1].meters));
      }
    });

    test('does not fire the same milestone twice', () {
      final track = buildTrack(sim.straight(meters: 3000));
      final engine = MilestoneEngine();
      final first = engine.update(track);
      final second = engine.update(track);
      expect(first, isNotEmpty);
      expect(second, isEmpty);
    });

    test('milestone fires immediately on crossing, not at completion', () {
      final engine = MilestoneEngine();
      final builder = TrackBuilder();
      final points = sim.straight(meters: 1500);
      builder.start(points.first.timestamp);

      var firedAt = -1;
      for (var i = 0; i < points.length; i++) {
        builder.add(points[i]);
        final fired = engine.update(builder);
        if (fired.any((m) => m.label == '1K') && firedAt < 0) {
          firedAt = i;
        }
      }
      expect(firedAt, greaterThan(0));
      // 1 km at 5:00/km = 300 s, so it must fire around sample 300 of 450.
      expect(firedAt, closeTo(300, 12));
    });

    test('whole kilometres beyond 10K are generated', () {
      final track = buildTrack(sim.straight(meters: 12100));
      final engine = MilestoneEngine();
      final fired = engine.update(track);
      expect(fired.map((m) => m.label), contains('11K'));
      expect(fired.map((m) => m.label), contains('12K'));
    });

    test('nextMilestone advances past the current distance', () {
      final engine = MilestoneEngine();
      final next = engine.nextMilestone(1200);
      expect(next.meters, greaterThan(1200));
      expect(next.label, '1MI');
    });

    test('milestone marks a PR when faster than the stored best', () {
      final track = buildTrack(
        sim.straight(meters: 1200, paceSecondsPerKm: 300),
      );
      final engine = MilestoneEngine();
      final fired = engine.update(track, bestTimes: {1000: 400});
      final oneK = fired.firstWhere((m) => m.label == '1K');
      expect(oneK.isPersonalRecord, isTrue);
      expect(oneK.deltaSeconds, lessThan(0));
    });
  });

  group('Rolling PR engine', () {
    final pr = PrEngine();

    test('finds the fastest 1 km in a 5 km run', () {
      final track = buildTrack(
        sim.straight(meters: 5000, paceSecondsPerKm: 300),
      );
      final effort = pr.fastestEffort(track, 1000);
      expect(effort, isNotNull);
      expect(effort!.distanceMeters, 1000);
      expect(effort.duration.inSeconds, closeTo(300, 6));
    });

    test('PR is not restricted to kilometre-aligned boundaries', () {
      // Fast 1 km in the middle of a slower run: 2 km easy, 1 km fast, 2 km easy.
      final points = <GpsPoint>[];
      final start = DateTime(2026, 1, 1, 8);
      var t = 0;
      var distance = 0.0;
      while (distance < 5000) {
        final inFastBlock = distance >= 2000 && distance < 3000;
        final pace = inFastBlock ? 240.0 : 360.0;
        final speed = 1000.0 / pace;
        final (la, lo) = Geo.offset(lat, lon, distance, 0);
        points.add(
          GpsPoint(
            lat: la,
            lon: lo,
            timestamp: start.add(Duration(seconds: t)),
            accuracy: 4,
            speed: speed,
          ),
        );
        t += 1;
        distance += speed;
      }
      final track = buildTrack(points);
      final effort = pr.fastestEffort(track, 1000);
      expect(effort, isNotNull);
      // The fast block is 4:00/km = 240 s.
      expect(effort!.duration.inSeconds, closeTo(240, 8));
      // And it must start inside the fast block, not at 0.
      expect(effort.startMeters, greaterThan(1900));
      expect(effort.startMeters, lessThan(2100));
    });

    test('finds a 1 mile PR inside a longer activity', () {
      final track = buildTrack(
        sim.straight(meters: 5000, paceSecondsPerKm: 300),
      );
      final effort = pr.fastestEffort(track, Distances.mile);
      expect(effort, isNotNull);
      expect(effort!.duration.inSeconds, closeTo(483, 10));
    });

    test('returns null when the activity is shorter than the distance', () {
      final track = buildTrack(sim.straight(meters: 800));
      expect(pr.fastestEffort(track, 1000), isNull);
    });

    test('rejects implausibly fast efforts from GPS drift', () {
      // A 1 km "effort" in 60 s is 1:00/km — physically impossible.
      final points = <GpsPoint>[];
      final start = DateTime(2026, 1, 1, 8);
      for (var i = 0; i <= 60; i++) {
        final (la, lo) = Geo.offset(lat, lon, i * 16.7, 0);
        points.add(
          GpsPoint(
            lat: la,
            lon: lo,
            timestamp: start.add(Duration(seconds: i)),
            accuracy: 4,
            speed: 16.7,
          ),
        );
      }
      final track = buildTrack(points);
      expect(pr.fastestEffort(track, 1000), isNull);
    });

    test('allEfforts returns every configured distance that fits', () {
      final track = buildTrack(sim.straight(meters: 6000));
      final efforts = pr.allEfforts(track);
      expect(efforts.keys, contains(1000.0));
      expect(efforts.keys, contains(5000.0));
      expect(efforts.keys, isNot(contains(10000.0)));
    });

    test('live comparison reports ahead when faster than PR', () {
      final track = buildTrack(
        sim.straight(meters: 2000, paceSecondsPerKm: 280),
      );
      final comparisons = pr.liveComparisons(track, {1000: 300});
      final oneK = comparisons.firstWhere((c) => c.label == '1K');
      expect(oneK.isAhead, isTrue);
      expect(oneK.deltaSeconds, lessThan(0));
    });

    test('live comparison reports behind when slower than PR', () {
      final track = buildTrack(
        sim.straight(meters: 2000, paceSecondsPerKm: 320),
      );
      final comparisons = pr.liveComparisons(track, {1000: 300});
      final oneK = comparisons.firstWhere((c) => c.label == '1K');
      expect(oneK.isAhead, isFalse);
      expect(oneK.deltaSeconds, greaterThan(0));
    });

    test('consistency score is high for even pacing', () {
      final track = buildTrack(
        sim.straight(meters: 5000, paceSecondsPerKm: 300),
      );
      final result = splits.compute(track, unitMeters: 1000, unitLabel: 'km');
      expect(pr.consistency(result), greaterThan(0.9));
    });
  });
}
