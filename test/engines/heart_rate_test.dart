import 'dart:math' as math;

import 'package:aawara_run/domain/engines/heart_rate.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

/// [minutes] of points, one a second.
List<TrackPoint> points(int seconds, {Map<int, int> pauses = const {}}) {
  final t0 = DateTime(2026, 11, 20, 7);
  var moving = 0;
  return [
    for (var i = 0; i < seconds; i++)
      TrackPoint(
        point: GpsPoint(
          lat: 0,
          lon: 0,
          timestamp: t0.add(Duration(seconds: i)),
        ),
        cumulativeMeters: i * 3.0,
        elapsed: Duration(seconds: i),
        moving: Duration(seconds: pauses.containsKey(i) ? moving : moving = i),
      ),
  ];
}

void main() {
  test('parses 8-bit and 16-bit heart rate measurements', () {
    expect(parseHeartRateMeasurement([0x00, 72]), 72);
    expect(parseHeartRateMeasurement([0x06, 150]), 150); // contact bits set
    expect(parseHeartRateMeasurement([0x01, 0x2C, 0x01]), 300);
    expect(parseHeartRateMeasurement([0x04, 0]), isNull, reason: 'no reading');
    expect(parseHeartRateMeasurement([]), isNull);
    expect(parseHeartRateMeasurement([0x01, 5]), isNull, reason: 'too short');
  });

  test('zone bounds for a max of 190', () {
    expect(HeartZones.bounds(190), [
      (95, 114),
      (114, 133),
      (133, 152),
      (152, 171),
      (171, 190),
    ]);
  });

  test('time in zones uses moving time and skips gaps', () {
    final t = points(301);
    final hr = [
      for (var i = 0; i < 301; i++) i < 100 ? 120 : (i < 200 ? null : 165),
    ];
    final z = HeartZones.timeIn(t, hr, 190);
    expect(z[1], const Duration(seconds: 100)); // 120 is 63%
    expect(z[3], const Duration(seconds: 100)); // 165 is 87%
    expect(z.fold<int>(0, (s, d) => s + d.inSeconds), 200);
  });

  test('TRIMP grows with intensity and time', () {
    final t = points(1801); // 30 min
    double score(int bpm) =>
        trimp(t, List.filled(t.length, bpm), max: 190, rest: 60);
    expect(score(130), lessThan(score(160)));
    final hrr = (150 - 60) / (190 - 60);
    expect(score(150), closeTo(30 * hrr * 0.64 * math.exp(1.92 * hrr), 0.2));
    expect(trimp(t, List.filled(t.length, null), max: 190, rest: 60), 0);
  });

  test('average and max ignore gaps; none gives null', () {
    expect(HeartStats.of([100, null, 120, 140]), (120, 140));
    expect(HeartStats.of([null, null]), isNull);
    expect(HeartStats.of(const []), isNull);
  });
}
