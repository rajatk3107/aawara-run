import 'package:aawara_run/domain/engines/grade_adjust.dart';
import 'package:aawara_run/domain/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

/// A straight track at [secPerKm] with a point every 5 m whose altitude
/// follows [alt] (metres along → altitude), or none.
List<TrackPoint> track(
  double meters,
  double secPerKm, {
  double? Function(double m)? alt,
}) {
  final t0 = DateTime(2026, 11, 1, 7);
  return [
    for (var m = 0.0; m <= meters; m += 5)
      TrackPoint(
        point: GpsPoint(
          lat: 12.97 + m / 111000,
          lon: 77.59,
          timestamp: t0.add(Duration(milliseconds: (m * secPerKm).round())),
          altitude: alt?.call(m),
        ),
        cumulativeMeters: m,
        elapsed: Duration(milliseconds: (m * secPerKm).round()),
        moving: Duration(milliseconds: (m * secPerKm).round()),
      ),
  ];
}

void main() {
  test('cost on the flat is 3.6 and rises uphill', () {
    expect(GradeAdjust.cost(0), 3.6);
    expect(GradeAdjust.cost(0.05), greaterThan(4.5));
    expect(GradeAdjust.cost(-0.05), lessThan(3.0));
    expect(GradeAdjust.cost(0.9), GradeAdjust.cost(0.3), reason: 'clamped');
  });

  test('on the flat, grade-adjusted pace equals pace', () {
    expect(
      GradeAdjust.gapSecondsPerKm(track(2000, 360, alt: (_) => 900)),
      closeTo(360, 0.5),
    );
  });

  test('uphill, grade-adjusted pace is faster than pace', () {
    final gap = GradeAdjust.gapSecondsPerKm(
      track(2000, 420, alt: (m) => 900 + m * 0.05),
    )!;
    expect(gap, lessThan(340));
    expect(gap, closeTo(420 * 3.6 / GradeAdjust.cost(0.05), 6));
  });

  test('gently downhill, grade-adjusted pace is slower than pace', () {
    expect(
      GradeAdjust.gapSecondsPerKm(
        track(2000, 330, alt: (m) => 1000 - m * 0.05),
      )!,
      greaterThan(400),
    );
  });

  test('noisy altitude on the flat is smoothed away', () {
    final gap = GradeAdjust.gapSecondsPerKm(
      track(2000, 360, alt: (m) => 900 + ((m ~/ 5).isEven ? 1.0 : -1.0)),
    )!;
    expect(gap, closeTo(360, 8));
  });

  test('no altitude means no grade-adjusted pace', () {
    expect(GradeAdjust.gapSecondsPerKm(track(2000, 360)), isNull);
    expect(GradeAdjust.gapSecondsPerKm(const []), isNull);
  });
}
