import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/route_follower.dart';
import 'package:aawara_run/domain/engines/route_privacy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lat0 = 12.9716, lon0 = 77.5946;
  RoutePoint at(double north, [double east = 0]) =>
      Geo.offset(lat0, lon0, north, east);
  final t0 = DateTime(2026, 11, 28, 7);

  // 1 km straight north.
  final line = [for (var m = 0; m <= 1000; m += 50) at(m.toDouble())];

  /// Feeds one fix per second; [east] gives the sideways offset at each
  /// metre north.
  List<RouteEvent> run(RouteFollower f, List<(double, double)> fixes) {
    final events = <RouteEvent>[];
    for (final (i, (n, e)) in fixes.indexed) {
      final (lat, lon) = at(n, e);
      events.addAll(f.update(lat, lon, t0.add(Duration(seconds: i))));
    }
    return events;
  }

  test('running the route never alerts and counts down', () {
    final f = RouteFollower(line);
    final events = run(f, [
      for (var m = 0; m <= 600; m += 3) (m.toDouble(), 0),
    ]);
    expect(events, isEmpty);
    expect(f.started, isTrue);
    expect(f.progress, closeTo(600, 2));
    expect(f.remaining, closeTo(400, 2));
    expect(f.offRoute, isFalse);
  });

  test('20 m of drift never alerts', () {
    final f = RouteFollower(line);
    final events = run(f, [
      for (var m = 0; m <= 600; m += 3) (m.toDouble(), m % 2 == 0 ? 20 : -20),
    ]);
    expect(events, isEmpty);
  });

  test('a detour alerts after 10 s and again when back', () {
    final f = RouteFollower(line);
    final fixes = <(double, double)>[
      for (var m = 0; m < 300; m += 3) (m.toDouble(), 0),
      for (var s = 0; s < 20; s++) (300, 100), // 100 m east for 20 s
      for (var m = 300; m <= 400; m += 3) (m.toDouble(), 0),
    ];
    final events = <(int, RouteEvent)>[];
    for (final (i, (n, e)) in fixes.indexed) {
      final (lat, lon) = at(n, e);
      for (final ev in f.update(lat, lon, t0.add(Duration(seconds: i)))) {
        events.add((i, ev));
      }
    }
    expect(events.map((e) => e.$2.runtimeType), [OffRoute, BackOnRoute]);
    expect(events.first.$1 - 100, inInclusiveRange(10, 11));
    expect(f.offRoute, isFalse);
  });

  test('one wild fix does not alert', () {
    final f = RouteFollower(line);
    final events = run(f, [
      for (var m = 0; m < 300; m += 3) (m.toDouble(), 0),
      (300, 200),
      for (var m = 303; m <= 400; m += 3) (m.toDouble(), 0),
    ]);
    expect(events, isEmpty);
  });

  test('walking to the start is quiet', () {
    final f = RouteFollower(line);
    final events = run(f, [
      for (var s = 200; s >= 0; s -= 2) (0, s.toDouble()), // from 200 m east
      for (var m = 0; m <= 100; m += 3) (m.toDouble(), 0),
    ]);
    expect(events, isEmpty);
    expect(f.started, isTrue);
  });

  test('out-and-back progress keeps growing past the turn', () {
    final outAndBack = [
      for (var m = 0; m <= 500; m += 50) at(m.toDouble()),
      for (var m = 450; m >= 0; m -= 50) at(m.toDouble(), 8),
    ];
    final f = RouteFollower(outAndBack);
    expect(f.length, closeTo(1000, 10));
    var last = 0.0;
    for (final (i, m) in [
      for (var m = 0; m <= 500; m += 4) m,
      for (var m = 500; m >= 0; m -= 4) m,
    ].indexed) {
      final (lat, lon) = at(m.toDouble(), i > 125 ? 8 : 0);
      f.update(lat, lon, t0.add(Duration(seconds: i)));
      expect(f.progress, greaterThanOrEqualTo(last));
      last = f.progress;
      if (i == 60) expect(f.progress, lessThan(300)); // still on the way out
    }
    expect(f.progress, greaterThan(950));
  });

  test('the finish fires once', () {
    final f = RouteFollower(line);
    final events = run(f, [
      for (var m = 0; m <= 1000; m += 4) (m.toDouble(), 0),
      for (var s = 0; s < 5; s++) (1000, 0),
    ]);
    expect(events.whereType<RouteFinished>(), hasLength(1));
    expect(f.finished, isTrue);
    expect(f.remaining, closeTo(0, 5));
  });

  test('a loop does not finish at the start, only at the end', () {
    // A 250 m square, starting and ending at the same corner.
    final square = [
      for (var m = 0; m <= 250; m += 25) at(m.toDouble()),
      for (var m = 25; m <= 250; m += 25) at(250, m.toDouble()),
      for (var m = 225; m >= 0; m -= 25) at(m.toDouble(), 250),
      for (var m = 225; m >= 0; m -= 25) at(0, m.toDouble()),
    ];
    final f = RouteFollower(square);
    expect(f.length, closeTo(1000, 2));
    final fixes = <(double, double)>[
      for (var m = 0; m <= 250; m += 3) (m.toDouble(), 0),
      for (var m = 0; m <= 250; m += 3) (250, m.toDouble()),
      for (var m = 250; m >= 0; m -= 3) (m.toDouble(), 250),
      for (var m = 250; m >= 0; m -= 3) (0, m.toDouble()),
    ];
    final events = <(int, RouteEvent)>[];
    for (final (i, (n, e)) in fixes.indexed) {
      final (lat, lon) = at(n, e);
      for (final ev in f.update(lat, lon, t0.add(Duration(seconds: i)))) {
        events.add((i, ev));
      }
      if (i == 5) expect(f.progress, lessThan(30));
    }
    expect(events.map((e) => e.$2.runtimeType), [RouteFinished]);
    expect(events.single.$1, greaterThan(fixes.length - 15));
  });
}
