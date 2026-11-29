import 'package:aawara_run/domain/engines/exercise_log.dart';
import 'package:aawara_run/domain/engines/muscle_map.dart';
import 'package:flutter_test/flutter_test.dart';

const _hevy =
    'Logged with hevyapp.com\n\nBand Pullaparts\nSet 1: 10 reps \n\n'
    'Iso-Lateral High Row (Machine)\nSet 1: 12.5 kg x 10 \nSet 2: 20 kg x 10 \n'
    'Set 3: 25 kg x 9 \nSet 4: 30 kg x 7 \nSet 5: 30 kg x 7 \n\n'
    'Deadlift (Barbell)\nSet 1: 120 kg x 2 \n\n'
    'Incline Dumbbell Bench Press\nSet 1: 10 kg x 12\nSet 2: 10 kg x 12\n\n'
    'Bicep Curl (Dumbbell)\nSet 1: 5 kg x 22 \nSet 2: 7.5 kg x 12 \n\n'
    'Treadmill\nSet 1: 0.3km - 6min\n';

void main() {
  group('ExerciseLog', () {
    final log = ExerciseLog.parse(_hevy);

    test('reads every exercise and skips the header line', () {
      expect(log.map((e) => e.name), [
        'Band Pullaparts',
        'Iso-Lateral High Row (Machine)',
        'Deadlift (Barbell)',
        'Incline Dumbbell Bench Press',
        'Bicep Curl (Dumbbell)',
        'Treadmill',
      ]);
      expect(log[1].sets, hasLength(5));
      expect(log[1].sets[0].kg, 12.5);
      expect(log[1].sets[0].reps, 10);
      expect(log[0].sets.single.reps, 10);
      expect(log[0].sets.single.kg, isNull);
      expect(log[5].sets.single.raw, '0.3km - 6min');
    });

    test('summaries read like a logbook', () {
      expect(log[1].summary, '5 sets · top 30 kg × 7');
      expect(log[3].summary, '2×12 @ 10 kg');
      expect(log[2].summary, '1×2 @ 120 kg');
      expect(log[0].summary, '10 reps');
      expect(log[5].summary, '0.3km - 6min');
    });

    test('the top exercise moved the most weight', () {
      expect(ExerciseLog.top(log)!.name, 'Iso-Lateral High Row (Machine)');
    });

    test('pounds become kilograms', () {
      final e = ExerciseLog.parse('Squat\nSet 1: 225 lbs x 5').single;
      expect(e.sets.single.kg, closeTo(102.06, 0.01));
    });

    test('totals match what Hevy reports', () {
      final t = ExerciseLog.totals(log)!;
      // Row 970 + deadlift 240 + bench 240 + curls 200.
      expect(t.weightKg, 970 + 240 + 240 + 200);
      expect(t.sets, 12);
      expect(t.reps, 10 + 43 + 2 + 24 + 34);
      expect(ExerciseLog.totals(const []), isNull);
    });

    test('plain text has no exercises', () {
      expect(ExerciseLog.parse('Easy run, felt good.'), isEmpty);
      expect(ExerciseLog.parse(null), isEmpty);
    });
  });

  group('MuscleMap', () {
    Set<Muscle> primary(String name) => {
      for (final e in MuscleMap.forExercise(name).entries)
        if (e.value == 1) e.key,
    };

    test('names map to the muscles they work', () {
      expect(primary('Incline Dumbbell Bench Press'), {Muscle.chest});
      expect(primary('Seated Cable Row - V Grip (Cable)'), {Muscle.upperBack});
      expect(primary('Lat Pulldown (Cable)'), {Muscle.upperBack});
      expect(primary('Bicep Curl (Dumbbell)'), {Muscle.biceps});
      expect(primary('Lying Leg Curl (Machine)'), {Muscle.hamstrings});
      expect(primary('Leg Extension (Machine)'), {Muscle.quads});
      expect(primary('Triceps Kickback (Dumbbell)'), {Muscle.triceps});
      expect(primary('Crunch'), {Muscle.abs});
      expect(primary('Flat Bench Press (Barbell)'), {Muscle.chest});
      expect(primary('Lateral Raise (Dumbbell)'), {Muscle.shoulders});
      expect(primary('Squat (Barbell)'), {Muscle.quads, Muscle.glutes});
    });

    test('a session without exercises is guessed from its name', () {
      expect(MuscleMap.fromName('Chest')[Muscle.chest], 1);
      expect(
        MuscleMap.fromName('Leg day').keys,
        containsAll([Muscle.quads, Muscle.hamstrings, Muscle.glutes]),
      );
      expect(MuscleMap.fromName('Push')[Muscle.triceps], 1);
      expect(MuscleMap.fromName('Pull day')[Muscle.upperBack], 1);
      expect(MuscleMap.fromName('Morning Weight Training'), isEmpty);
    });

    test('cardio and unknown names work nothing', () {
      expect(MuscleMap.forExercise('Treadmill'), isEmpty);
      expect(MuscleMap.forExercise('Mystery Move'), isEmpty);
    });

    test('the most worked muscle is 1 and the rest are relative', () {
      final worked = MuscleMap.of(ExerciseLog.parse(_hevy));
      expect(worked[Muscle.upperBack], 1.0);
      expect(worked[Muscle.chest]! < 1, isTrue);
      expect(worked.containsKey(Muscle.calves), isFalse);
      expect(MuscleMap.of(const []), isEmpty);
    });
  });
}
