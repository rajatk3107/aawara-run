import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/domain/engines/route_geometry.dart';
import 'package:aawara_run/domain/engines/route_privacy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lat0 = 12.9716, lon0 = 77.5946;
  RoutePoint north(double m) => Geo.offset(lat0, lon0, m, 0);
  final line = [for (var m = 0; m <= 1000; m += 100) north(m.toDouble())];

  test('length of a straight 1 km line', () {
    expect(RouteGeometry.length(line), closeTo(1000, 1));
    expect(RouteGeometry.length(const []), 0);
    expect(RouteGeometry.length([line.first]), 0);
  });

  test('sample keeps both ends at the given spacing', () {
    final s = RouteGeometry.sample(line, 250);
    expect(s.first, line.first);
    expect(s.last, line.last);
    expect(s, hasLength(5)); // 0, 250, 500, 750, 1000
    expect(Geo.distance(s[1].$1, s[1].$2, s[0].$1, s[0].$2), closeTo(250, 1));
  });

  test('gain counts only the climbs', () {
    expect(RouteGeometry.gain([10, 15, 12, 20, 20, 5]), 13);
    expect(RouteGeometry.gain(const []), 0);
  });

  test('nearest gives the distance off and how far along', () {
    final p = Geo.offset(lat0, lon0, 420, 30); // 30 m east of the 420 m mark
    final (off, along) = RouteGeometry.nearest(line, p);
    expect(off, closeTo(30, 1));
    expect(along, closeTo(420, 1));
  });
}
