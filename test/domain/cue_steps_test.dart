import 'package:aawara_run/domain/models/cue_steps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('steps are 0.5, 1 and 2 of the chosen unit', () {
    expect(cueMeters(1, useMiles: false), 1000);
    expect(cueMeters(2, useMiles: false), 2000);
    expect(cueMeters(0.5, useMiles: true), closeTo(804.672, 1e-6));
    expect(cueMeters(1, useMiles: true), closeTo(1609.344, 1e-6));
  });

  test('a stored distance maps back to the nearest step', () {
    expect(cueStepIndex(500, useMiles: false), 0);
    expect(cueStepIndex(1000, useMiles: false), 1);
    expect(cueStepIndex(3218.688, useMiles: true), 2);
  });

  test('labels use the unit', () {
    expect(cueLabel(0.5, useMiles: false), '0.5 km');
    expect(cueLabel(1, useMiles: true), '1 mi');
    expect(cueLabel(2, useMiles: true), '2 mi');
  });

  test('switching units keeps the same step', () {
    expect(convertCue(2000, toMiles: true), closeTo(3218.688, 1e-6));
    expect(convertCue(1609.344, toMiles: false), 1000);
  });
}
