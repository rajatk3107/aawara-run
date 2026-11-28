import 'package:aawara_run/domain/engines/daniels.dart';
import 'package:aawara_run/domain/engines/fitness.dart';
import 'package:aawara_run/domain/models/effort_sample.dart';
import 'package:flutter_test/flutter_test.dart';

EffortSample e(double m, int seconds, DateTime at, [String id = 'a']) =>
    EffortSample(
      meters: m,
      time: Duration(seconds: seconds),
      date: at,
      activityId: id,
    );

void main() {
  final now = DateTime(2026, 11, 28, 9);

  test('the effort with the best VDOT wins, not the fastest time', () {
    final f = Fitness.estimate([
      e(5000, 25 * 60, DateTime(2026, 11, 1), 'five'), // VDOT ~38
      e(10000, 48 * 60, DateTime(2026, 11, 10), 'ten'), // VDOT ~42
      e(3000, 15 * 60, DateTime(2026, 11, 12), 'three'), // VDOT ~38
    ], now: now)!;
    expect(f.fromActivityId, 'ten');
    expect(f.fromMeters, 10000);
    expect(
      f.vdot,
      closeTo(Daniels.vdot(10000, const Duration(minutes: 48)), 1e-9),
    );
    expect(f.predictions.keys, [5000, 10000, 21097.5, 42195]);
    expect(f.predictions[10000]!.inSeconds, closeTo(48 * 60, 10));
    expect(f.paces.threshold, greaterThan(f.paces.interval));
  });

  test('short efforts and anything older than 12 weeks are ignored', () {
    expect(
      Fitness.estimate([
        e(1000, 200, DateTime(2026, 11, 20)),
        e(2000, 450, DateTime(2026, 11, 20)),
        e(5000, 20 * 60, DateTime(2026, 9, 1)),
      ], now: now),
      isNull,
    );
  });

  test('history has one point per month with data, oldest first', () {
    final h = Fitness.history([
      e(5000, 30 * 60, DateTime(2026, 6, 10)),
      e(5000, 27 * 60, DateTime(2026, 10, 5)),
      e(5000, 26 * 60, DateTime(2026, 11, 20)),
    ], now: now);
    final months = h.map((x) => x.$1).toList();
    // June's effort still counts for July and August (12-week window).
    expect(months, [
      DateTime(2026, 6),
      DateTime(2026, 7),
      DateTime(2026, 8),
      DateTime(2026, 10),
      DateTime(2026, 11),
    ]);
    expect(h.last.$2, greaterThan(h.first.$2));
  });
}
