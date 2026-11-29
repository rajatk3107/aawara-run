import 'exercise_log.dart';

/// Muscle groups the body figure can highlight.
enum Muscle {
  chest,
  shoulders,
  biceps,
  triceps,
  forearms,
  abs,
  obliques,
  traps,
  upperBack,
  lowerBack,
  glutes,
  quads,
  hamstrings,
  calves,
}

class _Rule {
  const _Rule(this.words, this.primary, [this.secondary = const []]);

  /// Any of these in the exercise name (lower case) matches.
  final List<String> words;
  final List<Muscle> primary;
  final List<Muscle> secondary;
}

/// Which muscles a workout worked, worked out from its exercise names.
class MuscleMap {
  // Order matters: the first rule that matches wins, so specific names
  // ("leg curl") come before general ones ("curl").
  static const _rules = [
    _Rule([
      'treadmill',
      'cycling',
      'bike',
      'elliptical',
      'rowing machine',
      'stair',
      ' walk',
      ' run',
      'jog',
      'cardio',
    ], []),
    _Rule(
      ['leg curl', 'hamstring', 'nordic', 'good morning'],
      [Muscle.hamstrings],
      [Muscle.glutes],
    ),
    _Rule(['leg extension'], [Muscle.quads]),
    _Rule(
      ['romanian', 'rdl', 'stiff leg'],
      [Muscle.hamstrings, Muscle.glutes],
      [Muscle.lowerBack],
    ),
    _Rule(
      ['deadlift', 'rack pull'],
      [Muscle.hamstrings, Muscle.glutes, Muscle.lowerBack],
      [Muscle.traps, Muscle.forearms, Muscle.quads],
    ),
    _Rule(['hip thrust', 'glute', 'bridge', 'abduct'], [Muscle.glutes], [
      Muscle.hamstrings,
    ]),
    _Rule(
      ['squat', 'leg press', 'lunge', 'step up', 'hack', 'split squat'],
      [Muscle.quads, Muscle.glutes],
      [Muscle.hamstrings],
    ),
    _Rule(['calf'], [Muscle.calves]),
    _Rule(['shrug'], [Muscle.traps]),
    _Rule(
      [
        'face pull',
        'rear delt',
        'reverse fly',
        'pullapart',
        'pull apart',
        'pull-apart',
      ],
      [Muscle.shoulders, Muscle.upperBack],
      [Muscle.traps],
    ),
    _Rule(['lateral raise', 'front raise', 'upright row'], [Muscle.shoulders], [
      Muscle.traps,
    ]),
    _Rule(
      ['shoulder press', 'overhead press', 'military', 'arnold', 'push press'],
      [Muscle.shoulders],
      [Muscle.triceps],
    ),
    _Rule(
      [
        ' row',
        'pull up',
        'pull-up',
        'pullup',
        'chin up',
        'chin-up',
        'pulldown',
        'pull down',
        ' lat ',
      ],
      [Muscle.upperBack],
      [Muscle.biceps, Muscle.forearms, Muscle.shoulders],
    ),
    _Rule(
      ['back extension', 'hyperextension', 'superman'],
      [Muscle.lowerBack],
      [Muscle.glutes],
    ),
    _Rule(
      [
        'tricep',
        'pushdown',
        'push down',
        'skull',
        'close grip',
        'kickback',
        'overhead extension',
        'french press',
      ],
      [Muscle.triceps],
    ),
    _Rule(['dip'], [Muscle.triceps, Muscle.chest], [Muscle.shoulders]),
    _Rule(
      [
        'bench',
        'chest',
        'incline',
        'decline',
        'fly',
        'flye',
        'push up',
        'push-up',
        'pushup',
        'pec',
        'crossover',
      ],
      [Muscle.chest],
      [Muscle.triceps, Muscle.shoulders],
    ),
    _Rule(['wrist', 'farmer', 'forearm', 'grip'], [Muscle.forearms]),
    _Rule(['hammer curl', 'reverse curl'], [Muscle.biceps, Muscle.forearms]),
    _Rule(['curl'], [Muscle.biceps], [Muscle.forearms]),
    _Rule(
      ['oblique', 'russian twist', 'side plank', 'woodchop', 'wood chop'],
      [Muscle.obliques],
      [Muscle.abs],
    ),
    _Rule(
      [
        'crunch',
        'sit up',
        'sit-up',
        'plank',
        'leg raise',
        ' ab ',
        ' abs ',
        'core',
        'hollow',
        'knee raise',
      ],
      [Muscle.abs],
      [Muscle.obliques],
    ),
  ];

  /// The muscles [name] works: primary at 1, supporting ones at 0.5.
  static Map<Muscle, double> forExercise(String name) {
    final n = ' ${name.toLowerCase()} ';
    for (final r in _rules) {
      if (r.words.any(n.contains)) {
        return {
          for (final m in r.secondary) m: 0.5,
          for (final m in r.primary) m: 1.0,
        };
      }
    }
    return const {};
  }

  /// How hard each muscle was worked, 0..1 relative to the most worked
  /// one; each exercise counts once per set. Empty when no exercise is
  /// recognised.
  static Map<Muscle, double> of(List<Exercise> exercises) {
    final load = <Muscle, double>{};
    for (final e in exercises) {
      final sets = e.sets.isEmpty ? 1 : e.sets.length;
      forExercise(e.name).forEach((m, w) {
        load[m] = (load[m] ?? 0) + w * sets;
      });
    }
    if (load.isEmpty) return const {};
    final most = load.values.reduce((a, b) => a > b ? a : b);
    return {for (final e in load.entries) e.key: e.value / most};
  }
}
