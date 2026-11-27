/// Voice-cue distances: 0.5, 1 or 2 of the runner's unit.
const List<double> cueSteps = [0.5, 1, 2];

const double _mile = 1609.344;

double _unit(bool useMiles) => useMiles ? _mile : 1000;

/// Metres for a step (0.5, 1 or 2) in the chosen unit.
double cueMeters(double step, {required bool useMiles}) =>
    step * _unit(useMiles);

/// The step nearest to [meters], as an index into [cueSteps].
int cueStepIndex(double meters, {required bool useMiles}) {
  final inUnits = meters / _unit(useMiles);
  var best = 0;
  for (var i = 1; i < cueSteps.length; i++) {
    if ((cueSteps[i] - inUnits).abs() < (cueSteps[best] - inUnits).abs()) {
      best = i;
    }
  }
  return best;
}

/// "0.5 km", "1 mi".
String cueLabel(double step, {required bool useMiles}) {
  final n = step == step.roundToDouble()
      ? step.toStringAsFixed(0)
      : step.toString();
  return '$n ${useMiles ? 'mi' : 'km'}';
}

/// The same step in the other unit, e.g. 2 km → 2 mi.
double convertCue(double meters, {required bool toMiles}) {
  final index = cueStepIndex(meters, useMiles: !toMiles);
  return cueMeters(cueSteps[index], useMiles: toMiles);
}
