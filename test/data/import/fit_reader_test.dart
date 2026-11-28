import 'dart:typed_data';

import 'package:aawara_run/data/import/fit_reader.dart';
import 'package:aawara_run/data/import/imported_activity.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fit_writer.dart';

// Field definitions: (field number, size, base type).
const _record = [
  (253, 4, 0x86), // timestamp
  (0, 4, 0x85), // position_lat
  (1, 4, 0x85), // position_long
  (2, 2, 0x84), // altitude (scale 5, offset 500)
  (3, 1, 0x02), // heart_rate
  (5, 4, 0x86), // distance (cm)
];
const _session = [
  (5, 1, 0x00), // sport
  (6, 1, 0x00), // sub_sport
  (2, 4, 0x86), // start_time
  (7, 4, 0x86), // total_elapsed_time (ms)
  (8, 4, 0x86), // total_timer_time (ms)
  (9, 4, 0x86), // total_distance (cm)
  (11, 2, 0x84), // total_calories
];

final _start = DateTime.utc(2026, 11, 20, 1, 30);

FitWriter _run({bool bigEndian = false, int sport = 1, int subSport = 0}) {
  final w = FitWriter()
    ..define(0, 0, [(0, 1, 0x00)])
    ..data(0, [4])
    ..define(1, 20, _record, bigEndian: bigEndian);
  for (var i = 0; i < 3; i++) {
    w.data(1, [
      FitWriter.ts(_start.add(Duration(seconds: i * 10))),
      FitWriter.semi(12.97 + i * 0.0005),
      FitWriter.semi(77.59),
      ((920 + i + 500) * 5).round(),
      130 + i,
      i * 5500,
    ]);
  }
  w
    ..define(2, 18, _session)
    ..data(2, [
      sport,
      subSport,
      FitWriter.ts(_start),
      1800 * 1000,
      1750 * 1000,
      5030 * 100,
      410,
    ]);
  return w;
}

void main() {
  test('reads positions, times, altitude, heart rate and session totals', () {
    final a = readFit(_run().build());
    expect(a.points, hasLength(3));
    expect(a.points.first.lat, closeTo(12.97, 1e-6));
    expect(a.points.first.lon, closeTo(77.59, 1e-6));
    expect(a.points[1].timestamp, _start.add(const Duration(seconds: 10)));
    expect(a.points.first.altitude, closeTo(920, 0.2));
    expect(a.heartRate, [130, 131, 132]);
    expect(a.sport, SportType.run);
    expect(a.startedAt, _start);
    expect(a.elapsed, const Duration(seconds: 1800));
    expect(a.moving, const Duration(seconds: 1750));
    expect(a.distanceMeters, 5030);
    expect(a.calories, 410);
  });

  test('big-endian definitions decode the same', () {
    final a = readFit(_run(bigEndian: true).build());
    expect(a.points.last.lat, closeTo(12.971, 1e-6));
    expect(a.heartRate.last, 132);
  });

  test('compressed timestamp headers advance from the last full one', () {
    final w = FitWriter()
      ..define(0, 20, [(253, 4, 0x86), (0, 4, 0x85), (1, 4, 0x85)])
      ..data(0, [FitWriter.ts(_start), FitWriter.semi(1), FitWriter.semi(2)])
      ..define(1, 20, [(0, 4, 0x85), (1, 4, 0x85)]);
    final base = FitWriter.ts(_start) & 0x1F;
    // 5 s later, then 31 s after the start (each step stays under 32 s;
    // the low five bits wrap when base > 0).
    w.data(1, [
      FitWriter.semi(1.1),
      FitWriter.semi(2),
    ], compressedOffset: base + 5);
    w.data(1, [
      FitWriter.semi(1.2),
      FitWriter.semi(2),
    ], compressedOffset: base + 31);
    final a = readFit(w.build());
    expect(a.points.map((p) => p.timestamp.difference(_start).inSeconds), [
      0,
      5,
      31,
    ]);
  });

  test('developer fields and unknown messages are skipped', () {
    final w = FitWriter()
      ..define(0, 9999, [(0, 3, 0x0D)])
      ..data(0, [0x010203])
      ..define(
        1,
        20,
        [(253, 4, 0x86), (0, 4, 0x85), (1, 4, 0x85)],
        devSizes: [2, 4],
      )
      ..data(1, [FitWriter.ts(_start), FitWriter.semi(1), FitWriter.semi(2)])
      ..data(1, [
        FitWriter.ts(_start) + 1,
        FitWriter.semi(1.001),
        FitWriter.semi(2),
      ]);
    expect(readFit(w.build()).points, hasLength(2));
  });

  test('invalid positions and heart rates are dropped', () {
    final w = FitWriter()
      ..define(0, 20, [
        (253, 4, 0x86),
        (0, 4, 0x85),
        (1, 4, 0x85),
        (3, 1, 0x02),
      ])
      ..data(0, [FitWriter.ts(_start), 0x7FFFFFFF, 0x7FFFFFFF, 120])
      ..data(0, [
        FitWriter.ts(_start) + 1,
        FitWriter.semi(1),
        FitWriter.semi(2),
        0xFF,
      ]);
    final a = readFit(w.build());
    expect(a.points, hasLength(1));
    expect(a.heartRate, [null]);
  });

  test('sport and sub-sport map to our sports', () {
    expect(
      readFit(_run(sport: 1, subSport: 3).build()).sport,
      SportType.trailRun,
    );
    expect(readFit(_run(sport: 2).build()).sport, SportType.ride);
    expect(readFit(_run(sport: 11).build()).sport, SportType.walk);
    expect(
      readFit(_run(sport: 10, subSport: 20).build()).sport,
      SportType.weightTraining,
    );
    expect(readFit(_run(sport: 0).build()).sport, isNull);
  });

  test('a truncated file returns what came before the cut', () {
    final full = _run().build();
    final cut = Uint8List.sublistView(full, 0, full.length - 40);
    final a = readFit(cut);
    expect(a.points, isNotEmpty);
  });

  test('a file that is not FIT is refused', () {
    expect(
      () => readFit(Uint8List.fromList('<gpx/>'.codeUnits)),
      throwsA(isA<ImportFormatException>()),
    );
  });
}
