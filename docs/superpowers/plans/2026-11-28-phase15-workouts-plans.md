# Phase 15 — Workouts & plans Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Structured workouts with voice coaching and automatic laps per step; 5K/10K plans laid out on the calendar, with today's session on Home and Record.

**Architecture:**
- **Pure parts:**
  - `Workout` model with templates;
  - a `WorkoutSession` step engine (fed distance, moving time and recent pace; emits step changes and pace feedback);
  - a `PlanGenerator`.
- **RunController** forwards each GPS update to the session, laps at step boundaries (laps carry a label and target), and speaks the cues.
- **Storage:** workouts and the plan are JSON in `user_settings` (`workouts`, `training_plan`). A plan day counts as done when a run-family activity that day covers ≥ 70% of its target.

**Tech Stack:** Dart, Riverpod, Drift v6.

**Spec:** `docs/superpowers/specs/2026-11-28-round3-roadmap.md` (Phase 15).

## Global Constraints

- **Pace targets** come from `Daniels.paces(fitness.vdot)` at start:
  - Easy uses its own range.
  - Marathon, threshold, interval and repetition use ±5 s/km.
  - With no fitness there are no targets and no pace feedback.
- **Pace feedback:**
  - Only during work steps, from the last 30 s of moving time.
  - Starts after the first 20 s of the step.
  - Spoken at most every 45 s when outside the target by more than 5 s/km: "Ease off a little" / "Pick it up a little".
- **Step cues:**
  - "Warm up, 10 minutes, easy."
  - "Rep 3 of 6. 400 metres at interval pace."
  - "Recover, 90 seconds."
  - "Cool down, 10 minutes."
  - "Workout complete."
- **Plans:**
  - 4–16 weeks, ending on race day.
  - Weekly volume starts from max(recent 4-week average, 15 km for 5K / 20 km for 10K) and grows 8% a week.
  - Every 4th week is 20% lighter; the race week is 40% lighter, with the race on race day.
  - Days: 3 runs = Tue quality, Thu easy, Sat long; 4 runs = Tue quality, Wed easy, Fri easy, Sun long.
  - The long run is 30% of the week and capped at 18 km (5K) or 22 km (10K).
  - Quality alternates intervals and tempo.
- **Schema v6:** `laps.label` (text), `laps.kind` (text), `laps.target_fast` and `laps.target_slow` (real, s/km), all nullable.

## Review Focus

- A pause in the middle of a rep doesn't advance time-based steps (moving time drives them).
- Skipping the last step finishes the workout; finishing the run mid-workout keeps the laps so far.
- A plan whose race date is under 4 weeks away is refused with a message, not a broken plan.
- Moving a plan day to a day that already has a session swaps them.
- Miles mode cues say miles and per-mile paces.

---

### Task 1: Workout model, templates and `WorkoutSession`

**Files:** Create `lib/domain/models/workout.dart`, `lib/domain/engines/workout_session.dart`; Tests `test/domain/workout_test.dart`, `test/engines/workout_session_test.dart`.

**Produces:**
- `enum StepKind { warmup, work, recover, cooldown }`
- `enum PaceKind { none, easy, marathon, threshold, interval, repetition }`
- `class WorkoutStep { StepKind kind; double? meters; Duration? time; PaceKind pace; }`
- `class Workout { String id; String name; List<WorkoutStep> warmup; int reps; List<WorkoutStep> repeat; List<WorkoutStep> cooldown; List<WorkoutStep> get steps; Map toJson(); static Workout fromJson(Map) }`
- `Workout.templates` (Intervals 6×400 m, Cruise 3×1 mile, Tempo 20 min, Easy 30 min, Long run 12 km)
- `class ResolvedStep { WorkoutStep step; int? rep; int reps; (double, double)? target; }`
- `class WorkoutSession { WorkoutSession(List<ResolvedStep>); List<WorkoutEvent> update({required double meters, required Duration moving, double? recentPace}); List<WorkoutEvent> skip(); ResolvedStep? get current; double get remaining; bool get done; }`
- Events: `StepStarted(ResolvedStep, index)`, `PaceFeedback(bool tooFast)`, `WorkoutDone()`.

**Tests:** steps flatten in order; JSON round-trip; distance and time steps advance at their ends; a pause doesn't advance a time step; pace feedback is throttled and only in work steps after 20 s; skip moves on; the last step ends the workout.

### Task 2: Workouts in the recorder (schema v6)

**Files:** Modify `tables.dart`/`app_database.dart` (v6 lap columns), `activity_repository.dart` (save/read lap labels), `domain/models/activity.dart` (`Lap.label/kind/targetFast/targetSlow`), `run_controller.dart` (`startWorkout`, `skipStep`, `LiveStats.workout`), `voice_announcer.dart`/`audio_cues.dart` (workout phrases); Tests `test/integration/workout_run_test.dart`, `migration_test.dart`.

**Tests:** a scripted 6×400 m run laps at each step boundary with labels, saves them, and speaks the cues in order; skip laps early; pace feedback reaches the voice; v5→v6 migration.

### Task 3: Record screen and workout builder

**Files:** Create `lib/data/repositories/workout_repository.dart`, `lib/presentation/screens/workout_builder_screen.dart`, `lib/presentation/widgets/workout_picker.dart`; Modify `run_screen.dart` (pre-start chip `workout-chip`, banner `workout-banner`, `workout-skip`), `providers.dart`; Tests `test/widget/workout_ui_test.dart`.

**Tests:** pick a template and start → the banner shows step 1 and the target; skip advances; build a custom workout (reps, distance, rest) and it appears in the picker; it persists.

### Task 4: Plan generator and storage

**Files:** Create `lib/domain/models/training_plan.dart`, `lib/domain/engines/plan_generator.dart`, `lib/data/repositories/plan_repository.dart`; Tests `test/engines/plan_generator_test.dart`, `test/integration/plan_repository_test.dart`.

**Tests:** weeks count and the race on race day; days per week for 3 and 4 runs; growth, the recovery week and taper; the long-run cap; quality alternates; under 4 weeks is refused; completion matching (≥ 70% counts, other sports don't); move and swap days; JSON round-trip.

### Task 5: Plan screens, Home and Record

**Files:** Create `lib/presentation/screens/plan_screen.dart`, `plan_setup_sheet.dart`; Modify `progress_screen.dart` (`plan-card`), `home_screen.dart` (`plan-today`), `run_screen.dart` (today's workout preselected); Tests `test/widget/plan_ui_test.dart`.

**Tests:** set up a 10K plan → weeks show; Home shows today's session or rest; Record preselects today's workout; marking done by running; end plan.

### Task 6: Reps on the activity page

**Files:** Modify `activity_detail_screen.dart` (`_LapTable` shows the label and pace vs target: on target / fast / slow); Test `test/widget/workout_laps_test.dart`.
