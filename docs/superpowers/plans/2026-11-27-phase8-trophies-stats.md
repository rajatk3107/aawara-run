# Phase 8 — Trophies & statistics Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Offline trophies earned from your own history, and a statistics page (last 4 weeks, this year, all time) per sport.

**Architecture:** Two pure engines over `ActivityFacts` (no new tables): `StatsEngine.compute` and `TrophyEngine.evaluate`. Screens read `factsProvider`. The run summary lists trophies the new activity earned (`TrophyEngine` records which activity crossed each line).

**Tech Stack:** Dart, Riverpod, Flutter.

**Spec:** `docs/superpowers/specs/2026-11-27-round2-backup-photos-trophies-maps-sharing-design.md` (Phase 8).

## Global Constraints

- Thresholds are exact (a 4.98 km run is not a 5K), matching the records engine.
- Firsts (5K/10K/half/marathon) count run-family sports only; lifetime distance, counts, streaks, time of day and monthly badges count every sport.
- Early bird: start 04:00–05:59. Night owl: start at or after 21:00.
- Weeks start Monday (same as `ProgressEngine.mondayOf`).

## Review Focus

- A trophy's earned date is the activity that crossed the line, even if activities were added out of order (sort by start time first).
- Deleting the activity that earned a trophy moves the trophy to the next activity that qualifies (pure recompute — nothing stored).
- Statistics with no activities (or none for a sport) show zeros, not errors or NaN.
- A day streak spanning a month boundary counts as one streak.
- Monthly badges are per calendar month in local time.

---

### Task 1: `StatsEngine`

**Files:** Create `lib/domain/engines/stats_engine.dart`; Test `test/engines/stats_engine_test.dart`.

**Produces:** `class PeriodTotals { int count; double meters; Duration moving; double climb; }`, `class AllTimeStats { PeriodTotals totals; double longestMeters; double biggestClimb; double bestWeekMeters; DateTime? bestWeek; double bestMonthMeters; DateTime? bestMonth; int longestDayStreak; }`, `class StatsSummary { PeriodTotals last4Weeks; PeriodTotals thisYear; AllTimeStats allTime; }`, `StatsEngine.compute(List<ActivityFacts>, {required DateTime now, SportType? sport})`, `StatsEngine.longestDayStreak(List<ActivityFacts>)`.

Last 4 weeks = the 28 calendar days ending today.

Tests: empty → zeros; sport filter; last-4-weeks window edges; this-year excludes last December; best week / best month; longest streak across a month boundary; longest and biggest climb.

### Task 2: `TrophyEngine`

**Files:** Create `lib/domain/engines/trophy_engine.dart`; Test `test/engines/trophy_engine_test.dart`.

**Produces:** `enum TrophyKind { first, distance, count, streak, timeOfDay }`, `class TrophyDef { String id; String title; String description; TrophyKind kind; double target; }`, `class TrophyStatus { TrophyDef def; DateTime? earnedAt; String? activityId; double current; bool get earned; double get progress; }`, `class MonthlyBadge { String id; String title; DateTime month; DateTime earnedAt; String? activityId; }`, `class MonthlyGoal { String title; double current; double target; }`, `class TrophyCase { List<TrophyStatus> trophies; List<MonthlyBadge> monthly; List<MonthlyGoal> thisMonth; int get earnedCount; }`, `TrophyEngine.catalog`, `TrophyEngine.evaluate(List<ActivityFacts>, {required DateTime now})`, `TrophyEngine.earnedBy(TrophyCase, String activityId) → List<String>` (titles).

Catalog ids: `first-activity`, `first-5k`, `first-10k`, `first-half`, `first-marathon`, `total-50`, `total-100`, `total-250`, `total-500`, `total-1000`, `count-10`, `count-50`, `count-100`, `days-3`, `days-7`, `days-30`, `weeks-4`, `weeks-12`, `early-bird`, `night-owl`. Monthly: `<yyyy-MM>-50k` "November 50K", `-100k` "November 100K", `-10x` "November 10 activities", `-500m` "November 500 m climb".

Tests: first activity and first 5K dates; exact threshold (4,999 m is not a 5K); a ride does not earn a run first but counts toward total distance; cumulative distance crossing date; 3-day streak earned on the third day; 4-week streak; early bird / night owl boundaries; monthly badges per month and progress for this month; out-of-order input; `earnedBy` returns what one activity earned.

### Task 3: Statistics & Trophies screens, entry points, run summary

**Files:** Create `lib/presentation/screens/statistics_screen.dart`, `lib/presentation/screens/trophies_screen.dart`; Modify `you_screen.dart` (buttons `open-stats`, `open-trophies` "Trophies · 12"), `run_summary_screen.dart` (section `new-trophies` "New trophies" listing titles), `providers.dart` (`trophyCaseProvider`); Tests `test/widget/stats_trophies_test.dart`.

Tests: statistics shows the three sections and switches sport; trophies shows earned with date and in-progress with progress text, and this month's goals; You buttons open both; the run summary lists a trophy the activity earned.
