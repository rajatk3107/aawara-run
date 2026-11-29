/// One logged set: weight and reps when the line had them, else just the
/// text (e.g. "0.3km - 6min" for a cardio machine).
class ExerciseSet {
  const ExerciseSet({this.kg, this.reps, required this.raw});

  final double? kg;
  final int? reps;
  final String raw;

  /// Weight × reps; 0 for bodyweight or timed sets.
  double get volume => (kg ?? 0) * (reps ?? 0);
}

/// An exercise and its sets, as a strength app writes it into the
/// activity description.
class Exercise {
  const Exercise(this.name, this.sets);

  final String name;
  final List<ExerciseSet> sets;

  double get volume => sets.fold(0, (sum, s) => sum + s.volume);

  /// The heaviest set (most reps among equal weights); null when no set
  /// has a weight.
  ExerciseSet? get topSet {
    ExerciseSet? best;
    for (final s in sets) {
      if (s.kg == null) continue;
      if (best == null ||
          s.kg! > best.kg! ||
          (s.kg == best.kg && (s.reps ?? 0) > (best.reps ?? 0))) {
        best = s;
      }
    }
    return best;
  }

  /// "5×12 @ 10 kg" when every set matches, "5 sets · top 30 kg × 7"
  /// otherwise, "3 sets" or "10 reps" without weights.
  String get summary {
    final weighted = sets.where((s) => s.kg != null && s.reps != null);
    if (weighted.length == sets.length && sets.isNotEmpty) {
      final first = sets.first;
      final same = sets.every((s) => s.kg == first.kg && s.reps == first.reps);
      if (same) return '${sets.length}×${first.reps} @ ${_kg(first.kg!)} kg';
    }
    final top = topSet;
    final count = sets.length == 1 ? '1 set' : '${sets.length} sets';
    if (top != null) {
      return top.reps == null
          ? '$count · top ${_kg(top.kg!)} kg'
          : '$count · top ${_kg(top.kg!)} kg × ${top.reps}';
    }
    if (sets.length == 1 && sets.first.reps != null) {
      return '${sets.first.reps} reps';
    }
    if (sets.length == 1) return sets.first.raw;
    return count;
  }

  static String _kg(double kg) =>
      kg == kg.roundToDouble() ? '${kg.round()}' : '$kg';
}

/// Reads the exercise list strength apps such as Hevy put in an activity
/// description:
///
/// ```
/// Deadlift (Barbell)
/// Set 1: 120 kg x 2
/// Set 2: 130 kg x 1
/// ```
///
/// Anything that isn't a name followed by "Set N:" lines is ignored.
class ExerciseLog {
  static final _setLine = RegExp(
    r'^set\s*\d+\s*[:.]\s*(.*)$',
    caseSensitive: false,
  );
  static final _weightReps = RegExp(
    r'(\d+(?:\.\d+)?)\s*(kg|kgs|lb|lbs)\s*[x×]\s*(\d+)',
    caseSensitive: false,
  );
  static final _repsOnly = RegExp(r'^(\d+)\s*reps?\b', caseSensitive: false);

  static List<Exercise> parse(String? text) {
    if (text == null || text.trim().isEmpty) return const [];
    final lines = text.split(RegExp(r'\r?\n'));
    final out = <Exercise>[];
    String? name;
    var sets = <ExerciseSet>[];

    void flush() {
      if (name != null && sets.isNotEmpty) out.add(Exercise(name!, sets));
      name = null;
      sets = <ExerciseSet>[];
    }

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) {
        flush();
        continue;
      }
      final set = _setLine.firstMatch(line);
      if (set != null && name != null) {
        sets.add(_parseSet(set.group(1)!.trim()));
      } else if (set == null) {
        flush();
        name = line;
      }
    }
    flush();
    return out;
  }

  static ExerciseSet _parseSet(String body) {
    final wr = _weightReps.firstMatch(body);
    if (wr != null) {
      var kg = double.parse(wr.group(1)!);
      if (wr.group(2)!.toLowerCase().startsWith('lb')) kg *= 0.45359237;
      return ExerciseSet(kg: kg, reps: int.parse(wr.group(3)!), raw: body);
    }
    final r = _repsOnly.firstMatch(body);
    if (r != null) return ExerciseSet(reps: int.parse(r.group(1)!), raw: body);
    return ExerciseSet(raw: body);
  }

  /// Weight lifted (kg), sets and reps across [exercises]; null when
  /// there are no exercises. Matches what Hevy reports to Strava.
  static ({double weightKg, int sets, int reps})? totals(
    List<Exercise> exercises,
  ) {
    if (exercises.isEmpty) return null;
    var kg = 0.0;
    var sets = 0, reps = 0;
    for (final e in exercises) {
      for (final s in e.sets) {
        sets++;
        kg += s.volume;
        reps += s.reps ?? 0;
      }
    }
    return (weightKg: kg, sets: sets, reps: reps);
  }

  /// The exercise that moved the most weight; when nothing was weighed,
  /// the one with the most sets.
  static Exercise? top(List<Exercise> exercises) {
    if (exercises.isEmpty) return null;
    final byVolume = [...exercises]
      ..sort((a, b) => b.volume.compareTo(a.volume));
    if (byVolume.first.volume > 0) return byVolume.first;
    return ([
      ...exercises,
    ]..sort((a, b) => b.sets.length.compareTo(a.sets.length))).first;
  }
}
