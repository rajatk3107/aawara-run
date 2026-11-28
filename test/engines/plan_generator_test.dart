import 'package:aawara_run/domain/engines/plan_generator.dart';
import 'package:aawara_run/domain/engines/progress_engine.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/domain/models/training_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Saturday 28 Nov 2026; race Sunday 7 Feb 2027 (10 weeks on).
  final today = DateTime(2026, 11, 28, 9);
  final race = DateTime(2027, 2, 7);

  TrainingPlan plan({
    int runs = 3,
    PlanGoal goal = PlanGoal.tenK,
    double recent = 0,
  }) => PlanGenerator.generate(
    goal: goal,
    raceDate: race,
    runsPerWeek: runs,
    today: today,
    recentWeeklyMeters: recent,
  );

  test('the race is the last day, on race day', () {
    final p = plan();
    expect(p.days.last.session.kind, SessionKind.race);
    expect(p.days.last.date, race);
    expect(p.days.last.session.meters, 10000);
    expect(
      p.days.every((d) => !d.date.isBefore(DateTime(2026, 11, 28))),
      isTrue,
      reason: 'nothing in the past',
    );
  });

  test('three runs a week fall on Tue, Thu and Sat', () {
    final week = plan().weeks[2];
    expect(week.days.map((d) => d.date.weekday), [
      DateTime.tuesday,
      DateTime.thursday,
      DateTime.saturday,
    ]);
    expect(week.days.map((d) => d.session.kind), [
      isIn([SessionKind.intervals, SessionKind.tempo]),
      SessionKind.easy,
      SessionKind.long,
    ]);
  });

  test('four runs a week fall on Tue, Wed, Fri and Sun', () {
    final week = plan(runs: 4).weeks[2];
    expect(week.days.map((d) => d.date.weekday), [
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.friday,
      DateTime.sunday,
    ]);
  });

  test('volume grows, every 4th week is lighter, the race week tapers', () {
    final weeks = plan(recent: 25000).weeks;
    final vol = [for (final w in weeks) w.totalMeters];
    expect(vol[2], greaterThan(vol[1]));
    expect(vol[3], lessThan(vol[2]), reason: 'every 4th week is lighter');
    expect(vol[4], greaterThan(vol[3]));
    expect(vol.last, lessThan(vol[vol.length - 2]));
  });

  test('the long run is capped and quality alternates', () {
    final p = plan(recent: 80000);
    expect(
      p.days
          .where((d) => d.session.kind == SessionKind.long)
          .every((d) => d.session.meters <= 22000),
      isTrue,
    );
    final quality = [
      for (final d in p.days)
        if (d.session.kind == SessionKind.intervals ||
            d.session.kind == SessionKind.tempo)
          d.session.kind,
    ];
    for (var i = 1; i < quality.length; i++) {
      expect(quality[i], isNot(quality[i - 1]));
    }
  });

  test('a race under 4 weeks away is refused', () {
    expect(
      () => PlanGenerator.generate(
        goal: PlanGoal.fiveK,
        raceDate: DateTime(2026, 12, 12),
        runsPerWeek: 3,
        today: today,
      ),
      throwsA(isA<PlanException>()),
    );
  });

  test('a plan survives JSON', () {
    final p = plan(runs: 4);
    final back = TrainingPlan.fromJson(p.toJson());
    expect(back.goal, p.goal);
    expect(back.raceDate, p.raceDate);
    expect(
      back.days.map((d) => (d.date, d.session.kind, d.session.meters)),
      p.days.map((d) => (d.date, d.session.kind, d.session.meters)),
    );
  });

  test('a day is done by a run that day covering 70% of it', () {
    final p = plan();
    final day = p.days.firstWhere((d) => d.session.kind == SessionKind.easy);
    ActivityFacts run(double m, {SportType sport = SportType.run}) =>
        ActivityFacts(
          startedAt: day.date.add(const Duration(hours: 7)),
          distanceMeters: m,
          moving: const Duration(minutes: 30),
          elevationGain: 0,
          sport: sport,
        );
    final now = day.date.add(const Duration(days: 1));
    expect(
      PlanStatus.of(day, [run(day.session.meters * 0.75)], now: now),
      DayStatus.done,
    );
    expect(
      PlanStatus.of(day, [run(day.session.meters * 0.5)], now: now),
      DayStatus.missed,
    );
    expect(
      PlanStatus.of(day, [
        run(day.session.meters, sport: SportType.ride),
      ], now: now),
      DayStatus.missed,
    );
    expect(
      PlanStatus.of(day, const [], now: day.date.add(const Duration(hours: 6))),
      DayStatus.today,
    );
    expect(
      PlanStatus.of(
        day,
        const [],
        now: day.date.subtract(const Duration(days: 2)),
      ),
      DayStatus.upcoming,
    );
  });

  test('moving a day onto another session swaps them', () {
    final p = plan();
    final a = p.days[1], b = p.days[2];
    final moved = p.move(a.date, b.date);
    expect(
      moved.days.firstWhere((d) => d.date == b.date).session.kind,
      a.session.kind,
    );
    expect(
      moved.days.firstWhere((d) => d.date == a.date).session.kind,
      b.session.kind,
    );
    final empty = DateTime(a.date.year, a.date.month, a.date.day + 1);
    final shifted = p.move(a.date, empty);
    expect(shifted.days.any((d) => d.date == a.date), isFalse);
    expect(
      shifted.days.firstWhere((d) => d.date == empty).session.kind,
      a.session.kind,
    );
  });
}
