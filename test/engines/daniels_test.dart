import 'package:aawara_run/domain/engines/daniels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a 19:57 5K is a VDOT of 50', () {
    expect(
      Daniels.vdot(5000, const Duration(minutes: 19, seconds: 57)),
      closeTo(50, 0.3),
    );
  });

  test('VDOT 50 predicts the published race times', () {
    expect(Daniels.predict(50, 10000).inSeconds, closeTo(41 * 60 + 21, 20));
    expect(
      Daniels.predict(50, 21097.5).inSeconds,
      closeTo(3600 + 31 * 60 + 35, 45),
    );
    expect(
      Daniels.predict(50, 42195).inSeconds,
      closeTo(3 * 3600 + 10 * 60 + 49, 120),
    );
  });

  test('prediction and VDOT are inverse', () {
    final t = Daniels.predict(42.3, 5000);
    expect(Daniels.vdot(5000, t), closeTo(42.3, 0.05));
  });

  test('training paces for VDOT 50 match the tables', () {
    final p = Daniels.paces(50);
    expect(p.threshold, closeTo(255, 6)); // 4:15/km
    expect(p.interval, closeTo(235, 6)); // 3:55/km
    expect(p.repetition, closeTo(221, 6)); // 3:41/km
    expect(p.easy.$1, closeTo(306, 8)); // 5:06/km (faster end)
    expect(p.easy.$2, closeTo(338, 8)); // 5:38/km
    expect(
      p.marathon,
      closeTo(Daniels.predict(50, 42195).inSeconds / 42.195, 1),
    );
    expect(p.easy.$1, lessThan(p.easy.$2));
  });

  test('Riegel scales a 20:00 5K to a 41:42 10K', () {
    expect(
      Daniels.riegel(5000, const Duration(minutes: 20), 10000).inSeconds,
      closeTo(2502, 1.5),
    );
  });

  test('silly inputs give zero rather than NaN', () {
    expect(Daniels.vdot(0, const Duration(minutes: 20)), 0);
    expect(Daniels.vdot(5000, Duration.zero), 0);
  });
}
