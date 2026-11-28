import 'dart:math' as math;

import '../models/training_plan.dart';
import 'progress_engine.dart';

class PlanException implements Exception {
  const PlanException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Lays out a 5K or 10K plan from this week to race day.
abstract final class PlanGenerator {
  static const minWeeks = 4;
  static const maxWeeks = 16;

  static TrainingPlan generate({
    required PlanGoal goal,
    required DateTime raceDate,
    required int runsPerWeek,
    required DateTime today,
    double recentWeeklyMeters = 0,
  }) {
    final race = DateTime(raceDate.year, raceDate.month, raceDate.day);
    final todayDate = DateTime(today.year, today.month, today.day);
    final raceMonday = ProgressEngine.mondayOf(race);
    var firstMonday = ProgressEngine.mondayOf(todayDate);
    var weeks = raceMonday.difference(firstMonday).inDays ~/ 7 + 1;
    if (!race.isAfter(todayDate) || weeks < minWeeks) {
      throw const PlanException(
        'Pick a race at least 4 weeks away to build a plan',
      );
    }
    if (weeks > maxWeeks) {
      weeks = maxWeeks;
      firstMonday = DateTime(
        raceMonday.year,
        raceMonday.month,
        raceMonday.day - 7 * (maxWeeks - 1),
      );
    }

    final floor = goal == PlanGoal.fiveK ? 15000.0 : 20000.0;
    final longCap = goal == PlanGoal.fiveK ? 18000.0 : 22000.0;
    final base = math.max(recentWeeklyMeters, floor);
    // Tue, Thu, Sat — or Tue, Wed, Fri, Sun (offsets from Monday).
    final offsets = runsPerWeek >= 4 ? [1, 2, 4, 6] : [1, 3, 5];
    double half(double m) => (m / 500).round() * 500.0;

    final days = <PlanDay>[];
    for (var w = 0; w < weeks; w++) {
      final monday = DateTime(
        firstMonday.year,
        firstMonday.month,
        firstMonday.day + 7 * w,
      );
      DateTime day(int offset) =>
          DateTime(monday.year, monday.month, monday.day + offset);
      var volume = base * math.pow(1.08, w);
      final raceWeek = w == weeks - 1;
      if (raceWeek) {
        volume *= 0.6;
      } else if (w % 4 == 3) {
        volume *= 0.8;
      }

      final sessions = <(DateTime, PlanSession)>[];
      if (raceWeek) {
        // Two short easy runs early in the week, then the race.
        for (final (i, share) in [(0, 0.3), (1, 0.2)]) {
          final d = day(offsets[i]);
          if (d.isBefore(race)) {
            sessions.add((
              d,
              PlanSession(
                SessionKind.easy,
                math.max(3000, half(volume * share)),
              ),
            ));
          }
        }
        sessions.add((race, PlanSession(SessionKind.race, goal.meters)));
      } else {
        final long = math.min(longCap, half(volume * 0.30));
        final quality = math.max(5000.0, half(volume * 0.25));
        final easyCount = offsets.length - 2;
        final easy = math.max(
          3000.0,
          half((volume - long - quality) / easyCount),
        );
        final intervals = w.isEven;
        sessions.add((
          day(offsets.first),
          PlanSession(
            intervals ? SessionKind.intervals : SessionKind.tempo,
            quality,
            workoutId: intervals ? 'intervals-6x400' : 'tempo-20',
          ),
        ));
        for (var i = 1; i < offsets.length - 1; i++) {
          sessions.add((day(offsets[i]), PlanSession(SessionKind.easy, easy)));
        }
        sessions.add((day(offsets.last), PlanSession(SessionKind.long, long)));
      }
      for (final (date, session) in sessions) {
        if (!date.isBefore(todayDate)) days.add(PlanDay(date, session));
      }
    }
    return TrainingPlan(
      goal: goal,
      raceDate: race,
      runsPerWeek: runsPerWeek,
      days: days,
    );
  }
}
