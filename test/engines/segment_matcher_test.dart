import 'dart:math' as math;

import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/route_privacy.dart';
import 'package:aawara_run/domain/engines/segment_matcher.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

const _lat0 = 12.97, _lon0 = 77.59;
const _mLat = 1 / 111000.0;
final _mLon = 1 / (111000.0 * math.cos(_lat0 * math.pi / 180));

/// (east, north) metres → (lat, lon).
RoutePoint at(double east, double north) =>
    (_lat0 + north * _mLat, _lon0 + east * _mLon);

/// A track through [path] (metres east/north), a point every 5 m at
/// [secPerKm]; [pauses] maps a waypoint index to seconds stood still there.
List<TrackPoint> track(
  List<(double, double)> path, {
  double secPerKm = 300,
  Map<int, int> pauses = const {},
}) {
  final out = <TrackPoint>[];
  final t0 = DateTime(2026, 11, 20, 7);
  var ms = 0, cum = 0.0;
  RoutePoint? prev;
  void add(RoutePoint p) {
    if (prev != null) {
      final d = Geo.distance(prev!.$1, prev!.$2, p.$1, p.$2);
      cum += d;
      ms += (d * secPerKm).round();
    }
    prev = p;
    out.add(
      TrackPoint(
        point: GpsPoint(
          lat: p.$1,
          lon: p.$2,
          timestamp: t0.add(Duration(milliseconds: ms)),
        ),
        cumulativeMeters: cum,
        elapsed: Duration(milliseconds: ms),
        moving: Duration(milliseconds: ms),
      ),
    );
  }

  for (var w = 0; w < path.length - 1; w++) {
    final (x0, y0) = path[w];
    final (x1, y1) = path[w + 1];
    final len = math.sqrt((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0));
    final n = math.max(1, (len / 5).round());
    for (var k = 0; k < n; k++) {
      add(at(x0 + (x1 - x0) * k / n, y0 + (y1 - y0) * k / n));
    }
    final pause = pauses[w + 1];
    if (pause != null) {
      // Stood still: the clock runs, no distance.
      ms += pause * 1000;
    }
  }
  add(at(path.last.$1, path.last.$2));
  return out;
}

void main() {
  // A 500 m segment straight north.
  final segment = [for (var n = 0.0; n <= 500; n += 10) at(0, n)];

  test('a straight pass is found and timed', () {
    final t = track([(0, -200), (0, 800)]);
    final passes = SegmentMatcher.match(segment, 500, t);
    expect(passes, hasLength(1));
    expect(passes.single.meters, closeTo(500, 6));
    expect(passes.single.elapsed.inSeconds, closeTo(150, 3)); // 5:00/km
  });

  test('the other way does not count', () {
    expect(
      SegmentMatcher.match(segment, 500, track([(0, 800), (0, -200)])),
      isEmpty,
    );
  });

  test('leaving the segment midway does not count', () {
    expect(
      SegmentMatcher.match(
        segment,
        500,
        track([(0, -100), (0, 250), (300, 250), (300, 600)]),
      ),
      isEmpty,
    );
  });

  test('zigzagging far beyond its length does not count', () {
    final zig = <(double, double)>[(0, -50)];
    for (var n = 0.0; n <= 520; n += 20) {
      zig.add(((n ~/ 20).isEven ? 25.0 : -25.0, n));
    }
    zig.add((0, 560));
    expect(SegmentMatcher.match(segment, 500, track(zig)), isEmpty);
  });

  test('out, back and out again is two passes', () {
    final t = track([(0, -100), (0, 600), (0, -100), (0, 600)]);
    expect(SegmentMatcher.match(segment, 500, t), hasLength(2));
  });

  test('stopping inside the segment counts toward its time', () {
    final t = track([(0, -100), (0, 250), (0, 600)], pauses: {1: 60});
    final pass = SegmentMatcher.match(segment, 500, t).single;
    expect(pass.elapsed.inSeconds, closeTo(150 + 60, 3));
  });

  test('a loop segment matches once per lap', () {
    // A 100 × 100 m square, start and end at the same corner.
    const square = [
      (0.0, 0.0),
      (0.0, 100.0),
      (100.0, 100.0),
      (100.0, 0.0),
      (0.0, 0.0),
    ];
    final loopTrack = track(square);
    final seg = SegmentMatcher.thin(loopTrack);
    final laps = track([...square, ...square.skip(1), ...square.skip(1)]);
    expect(SegmentMatcher.match(seg, 400, laps), hasLength(3));
  });

  test('thin keeps a point about every 10 m and both ends', () {
    final t = track([(0, 0), (0, 500)]);
    final thin = SegmentMatcher.thin(t);
    expect(thin.first, (t.first.lat, t.first.lon));
    expect(thin.last, (t.last.lat, t.last.lon));
    expect(thin.length, closeTo(51, 2));
  });
}
