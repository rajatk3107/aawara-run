# Phase 14 — Performance insights Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** A race predictor, training paces, grade-adjusted pace (GAP) and pace zones, all computed on the phone from your own runs.

**Architecture:** Pure engines:
- `Daniels` — VDOT from a race, race time for a VDOT, pace at a % of VDOT.
- `Fitness` — best recent VDOT from stored best efforts, and its monthly history.
- `GradeAdjust` — Minetti cost of running on a grade.
- `PaceZones` — time in six zones relative to threshold pace.

Providers feed a Progress-tab card, an Insights screen, GAP on the activity page and a pace-zone section.

**Tech Stack:** Dart, Riverpod.

**Spec:** `docs/superpowers/specs/2026-11-28-round3-roadmap.md` (Phase 14).

## Global Constraints

- **VDOT (Daniels & Gilbert):**
  - `VO2(v) = −4.60 + 0.182258·v + 0.000104·v²` (v in m/min).
  - `%max(t) = 0.8 + 0.1894393·e^(−0.012778·t) + 0.2989558·e^(−0.1932605·t)` (t in minutes).
  - `VDOT = VO2 / %max`.
- **Training paces (fraction of VDOT):**
  - Easy 0.62–0.70 (range).
  - Marathon = predicted marathon pace.
  - Threshold 0.88.
  - Interval 0.975.
  - Repetition 1.05.
- **Fitness:** the best VDOT from efforts ≥ 3 km in the last 84 days (run-family efforts only; the best-effort table already holds only those).
- **Riegel cross-check:** `T2 = T1 · (D2/D1)^1.06`.
- **GAP:**
  - Altitude is smoothed over ±25 m of distance.
  - Grade is clamped to ±0.30.
  - Minetti `C(i) = 155.4i⁵ − 30.4i⁴ − 43.3i³ + 46.3i² + 19.5i + 3.6`.
  - Flat-equivalent distance = Σ d·C(i)/3.6.
  - GAP is only shown when the track has altitude.
- **Pace zones** (speed as a % of threshold speed): Z1 < 78, Z2 78–88, Z3 88–94, Z4 94–101, Z5 101–106, Z6 > 106. Pace is taken over 30 s windows of moving time.
- **Threshold:** the threshold pace comes from fitness; Settings › Training can override it (`threshold_pace` seconds/km).
- Phase 13 is deferred until the phone is connected (it needs on-device checks); this phase needs none.

## Review Focus

- With no effort ≥ 3 km in 84 days, the predictor says what's missing instead of showing stale or zero times.
- A track without altitude gives no GAP (not GAP = pace).
- Pace-zone times must add up to the moving time used (pauses excluded).
- Miles mode shows paces per mile.
- A user threshold override wins over the computed one.

---

### Task 1: `Daniels` engine

**Files:** Create `lib/domain/engines/daniels.dart`; Test `test/engines/daniels_test.dart`.

**Produces:** `abstract final class Daniels { static double vdot(double meters, Duration time); static Duration predict(double vdot, double meters); static double paceAt(double vdot, double fraction); static TrainingPaces paces(double vdot); static Duration riegel(double fromMeters, Duration fromTime, double toMeters); }`, `class TrainingPaces { (double, double) easy; double marathon; double threshold; double interval; double repetition; }` (seconds per km).

**Tests:** 5K in 19:57 → VDOT 50 ± 0.3. VDOT 50 → 10K 41:21 ± 20 s, marathon 3:10:49 ± 120 s. Threshold pace for VDOT 50 is 4:15/km ± 6 s; interval 3:55 ± 6 s. Riegel 5K 20:00 → 10K 41:42 ± 1 s.

### Task 2: `Fitness` from best efforts

**Files:** Create `lib/domain/engines/fitness.dart`; Modify `activity_repository.dart` (`effortsSince(DateTime)`: all best efforts ≥ 3 km with dates); `providers.dart` (`fitnessProvider`, `thresholdPaceProvider`); Test `test/engines/fitness_test.dart`.

**Produces:**
- `class FitnessEstimate { double vdot; double fromMeters; Duration fromTime; DateTime fromDate; String fromActivityId; Map<double, Duration> predictions; TrainingPaces paces; }`
- `Fitness.estimate(List<EffortSample>, {required DateTime now}) → FitnessEstimate?`
- `Fitness.history(List<EffortSample>, {required DateTime now, int months = 12}) → List<(DateTime month, double vdot)>`
- `class EffortSample { double meters; Duration time; DateTime date; String activityId; }`

**Tests:** the best VDOT wins over the fastest time; efforts under 3 km and older than 84 days are ignored; none → null; predictions for 5K/10K/half/marathon; history gives one point per month with data.

### Task 3: GAP and pace zones engines

**Files:** Create `lib/domain/engines/grade_adjust.dart`, `lib/domain/engines/pace_zones.dart`; Tests `test/engines/grade_adjust_test.dart`, `test/engines/pace_zones_test.dart`.

**Produces:**
- `GradeAdjust.cost(double grade)`
- `GradeAdjust.gapSecondsPerKm(List<TrackPoint>) → double?` (null without altitude)
- `PaceZones.bounds(double thresholdSecPerKm) → List<(double fastSec, double slowSec)>` (6 zones)
- `PaceZones.timeIn(List<TrackPoint>, double thresholdSecPerKm) → List<Duration>` (6)

**Tests:** flat GAP = pace; uphill GAP is faster than pace; downhill at −10 % is faster than flat; no altitude → null; noisy altitude is smoothed; zone bounds for threshold 5:00; zone times sum to moving time; a steady run sits in one zone.

### Task 4: Screens

**Files:**
- Create `lib/presentation/screens/insights_screen.dart`.
- Modify `progress_screen.dart` (card `predictor-card`), `activity_detail_screen.dart` (GAP stat `stat-gap`, section `pace-zones`), `settings_screen.dart` (Training › `setting-threshold`), `settings_repository.dart`/`run_controller.dart` (`thresholdPaceOverride`).
- Test `test/widget/insights_test.dart`.

**What it shows:**
- **Card:** 5K/10K/Half/Marathon predicted times, plus "From your 5K on 12 Nov".
- **Insights screen:** a fitness-score sparkline, predictions with Riegel, training paces, zone ranges.
- **Activity page:** GAP when it differs from pace by ≥ 3 s/km, and time in zones as six bars.

**Tests:** the card shows predictions, or the "Run 3 km or more" message; Insights lists paces in km and miles; the activity page shows GAP for a hilly run and none for a flat one; zones show; the threshold override changes the zones.
