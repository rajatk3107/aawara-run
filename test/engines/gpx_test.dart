import 'package:aawara_run/data/export/gpx_exporter.dart';
import 'package:aawara_run/domain/engines/track_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sim_route.dart';
import 'track_test.dart' show buildTrack;

void main() {
  const exporter = GpxExporter();
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  group('GPX export', () {
    test('produces a valid GPX 1.1 document', () {
      final track = buildTrack(sim.straight(meters: 500));
      final xml = exporter.export(
        name: 'Morning Run',
        startedAt: track.points.first.timestamp,
        track: track.points,
      );

      expect(xml, contains('version="1.1"'));
      expect(xml, contains('creator="Aawara Run"'));
      expect(xml, contains('<name>Morning Run</name>'));
      expect(xml, contains('<trkpt'));
      expect(xml, contains('<ele>'));
      expect(xml, contains('<time>'));
    });

    test('emits one trkpt per track point', () {
      final track = buildTrack(sim.straight(meters: 300));
      final xml = exporter.export(
        name: 'Test',
        startedAt: track.points.first.timestamp,
        track: track.points,
      );
      final count = '<trkpt'.allMatches(xml).length;
      expect(count, track.points.length);
    });

    test('round-trips coordinates through parse', () {
      final track = buildTrack(sim.straight(meters: 400));
      final xml = exporter.export(
        name: 'Round Trip',
        startedAt: track.points.first.timestamp,
        track: track.points,
      );

      final parsed = exporter.parse(xml);
      expect(parsed.length, track.points.length);
      expect(parsed.first.lat, closeTo(track.points.first.lat, 1e-5));
      expect(parsed.first.lon, closeTo(track.points.first.lon, 1e-5));
      expect(
        parsed.first.timestamp.toUtc().toIso8601String(),
        track.points.first.timestamp.toUtc().toIso8601String(),
      );
    });

    test('parsed points rebuild the same distance', () {
      final track = buildTrack(sim.straight(meters: 1000));
      final xml = exporter.export(
        name: 'Distance Check',
        startedAt: track.points.first.timestamp,
        track: track.points,
      );

      final parsed = exporter.parse(xml);
      final rebuilt = TrackBuilder();
      rebuilt.start(parsed.first.timestamp);
      for (final p in parsed) {
        rebuilt.add(p);
      }
      expect(rebuilt.distanceMeters, closeTo(track.distanceMeters, 5));
    });

    test('handles an empty track without throwing', () {
      final xml = exporter.export(
        name: 'Empty',
        startedAt: DateTime(2026, 1, 1),
        track: const [],
      );
      expect(xml, contains('<trkseg'));
      expect(exporter.parse(xml), isEmpty);
    });
  });
}
