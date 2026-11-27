# Phase 3 — Records & Progress Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans. Steps use checkbox (`- [ ]`) syntax.

**Goal:**
- A records rebuild, and crop.
- A wider PR ladder.
- A Best Efforts screen for each distance.
- "Same route" comparisons.
- A real **Progress** tab: charts with comparisons, streaks, training log and goals.
- Streak and goal cards on Home.

**Architecture:**
- New pure-Dart engines:
  - `RouteMatcher` (same-route detection)
  - `ProgressEngine` (period buckets, comparison, streaks, training-log grid, goal progress)
- A `RecordsService` (application layer) that replays every run's stored GPS points in chronological order to rebuild `best_efforts`, `personal_records` and their history. Crop reuses it.
- UI on top.

**Tech Stack:** Flutter 3.44, Riverpod 2.6, Drift 2.28 (no schema change; goals live in `user_settings` as JSON).

**Spec:** `docs/superpowers/specs/2026-11-26-strava-inspired-rebuild-design.md` (Records & Progress).

## Global Constraints

- Branch `phase-2-tracker`, per Rajat's instruction (2026-11-27): finish all phases on it. Commit locally per task (`phase3: …`) and never push.
- Every task ends with `flutter test` green and `dart analyze lib test` reporting **"No issues found!"**.
- Use Aawara Run's look only. Domain code stays pure Dart.
- Records only come from run sports (`SportType.countsTowardRunRecords`).
- Manual activities have no track, so they produce no efforts and are never route-matched.

## Review Focus

1. **Rebuild with zero run activities.** Clears records without throwing. → Task 1 test.
2. **Cropping the run that holds a PR.** The PR falls back to the next-best effort. → Task 2 test.
3. **Crop that leaves fewer than 2 points or under 50 m.** Rejected with `ArgumentError`; nothing changes. → Task 2 test.
4. **Progress over an empty history.** All-zero buckets, streak 0, no division by zero. → Task 4 test.
5. **Out-and-back on the same road vs a loop starting at the same place.** Not the same route. → Task 3 test.

---

### Task 1: Wider PR ladder and records rebuild

**Files:**
- Modify: `lib/domain/models/distances.dart`
- Create: `lib/application/records_service.dart`
- Modify: `lib/application/providers.dart` (add `recordsServiceProvider`)
- Modify: `lib/presentation/screens/settings_screen.dart` (wire "Rebuild records")
- Test: `test/integration/records_service_test.dart`

**Interfaces:**
- `Distances.defaultPrDistances` becomes:
  - 400 (`400M`), 804.672 (`½MI`), 1000 (`1K`), 1609.344 (`1MI`), 2000 (`2K`), 3000 (`3K`), 3218.688 (`2MI`), 5000 (`5K`), 10000 (`10K`)
  - 15000 (`15K`), 16093.44 (`10MI`), 20000 (`20K`), 21097.5 (`HALF`), 30000 (`30K`), 42195 (`MARATHON`)
  - `labelFor` returns these labels.
- `class RecordsService { RecordsService({required ActivityRepository activities, required PrRepository prs}); Future<int> rebuildAll({List<double> customDistances = const []}); }`
  - Clears `best_efforts`, `personal_records` and `personal_record_history`.
  - Replays each run-sport activity with at least 2 points, in `startedAt` order: `TrackBuilder` over stored points, `PrEngine.allEfforts`, then rank against efforts already rebuilt.
  - Writes `best_efforts` rows and the `applyEfforts` history.
  - Updates `activities.newPrCount`.
  - Returns the number of activities processed.
- Repository helpers as needed: `ActivityRepository.replaceBestEfforts(String id, List<BestEffort>)`, `PrRepository.clear()` (already exists; it must clear history too).

- [ ] **Step 1: Write the failing tests:**
  - `default ladder includes 400M through MARATHON with stable labels`
  - `rebuild with no activities clears records and returns 0`
  - `rebuild reproduces the same PRs and ranks a live recording produced`. Record 2 runs through `RunController`, snapshot `prs.all()` and `bestEffortsFor`, rebuild, and compare (same seconds and ranks).
  - `rebuild ignores rides and manual activities`
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Settings "Rebuild records" runs it and shows a snackbar "Rebuilt records from N runs".
- [ ] **Step 4:** `flutter test` green; analyzer: No issues found!
- [ ] **Step 5: Commit** `phase3: wider PR ladder and records rebuild`.

### Task 2: Crop

**Files:**
- Modify: `lib/data/repositories/activity_repository.dart`
- Create: `lib/presentation/screens/crop_activity_screen.dart`
- Modify: `lib/presentation/screens/activity_detail_screen.dart` (Crop entry next to Edit)
- Test: `test/integration/crop_test.dart`, `test/widget/crop_screen_test.dart`

**Interfaces:**
- `Future<void> ActivityRepository.cropActivity(String id, {required int startIndex, required int endIndex})`, with inclusive indices into `pointsFor(id)`.
  - Rebuilds `TrackBuilder` from the kept points.
  - Rewrites points (with renumbered sequence and recomputed cumulative/moving values), km and mile splits, and the summary columns: distance, moving, elapsed, pace, speed, elevation, max/min elevation, fastest split, point count, bounds.
  - Laps, loops and milestones outside the range are deleted.
  - Throws `ArgumentError` when fewer than 2 points remain, the kept distance is under 50 m, or the indices are invalid.
- After cropping, the UI calls `RecordsService.rebuildAll()`.
- `CropActivityScreen(activityId)`:
  - A `RangeSlider` over point indices with a live preview (start time offset, end time offset, distance, duration).
  - "Save crop", disabled until the range changes.
  - Back leaves without saving.

- [ ] **Step 1: Write the failing tests:**
  - `crop trims distance, time and splits`: 3 km run cropped to its middle ~1 km gives distance ≈ 1000 ± 30 and one km split.
  - `crop that removes a PR effort lets the next best take over after rebuild`
  - `crop to under 50 m or 1 point is rejected and nothing changes`
  - Widget: `crop screen previews the kept distance and saves`
- [ ] **Steps 2–5:** run (FAIL), implement, green, commit `phase3: crop activity`.

### Task 3: Same-route comparisons

**Files:**
- Create: `lib/domain/engines/route_matcher.dart`
- Modify: `lib/data/repositories/activity_repository.dart` (`matchedActivities`)
- Create: `lib/presentation/widgets/same_route_section.dart`
- Modify: `lib/presentation/screens/activity_detail_screen.dart`
- Test: `test/engines/route_matcher_test.dart`, `test/integration/matched_activities_test.dart`

**Interfaces:**
- `bool isSameRoute(List<GpsPoint> a, List<GpsPoint> b, {double endpointMeters = 150, double distanceTolerance = 0.10, double corridorMeters = 60, double coverage = 0.8})`:
  - Both starts are within `endpointMeters` of each other, and so are both ends.
  - Total distances are within ±10%.
  - At least 80% of each track's points (downsampled every 25 m) lie within `corridorMeters` of the other track. This is checked both ways.
- `class MatchedActivity { final String activityId; final String name; final DateTime startedAt; final double distanceMeters; final Duration moving; final double paceSecondsPerKm; }`
- `Future<List<MatchedActivity>> ActivityRepository.matchedActivities(String id)`:
  - Only run sports with tracks.
  - Includes the activity itself.
  - Ordered oldest first.
  - Empty when nothing else matches.
- `SameRouteSection`:
  - Heading "Same route · N runs".
  - This run's pace vs fastest and average.
  - A small pace trend line (one dot per run, fastest gold, current highlighted).
  - A list (date, pace, time). Tapping opens that activity.
  - Hidden when fewer than 2 matches.

- [ ] **Step 1: Write the failing tests:**
  - `identical routes match`
  - `same loop run in reverse direction matches` (endpoints coincide and the corridor holds)
  - `different routes from the same start do not match`
  - `out-and-back vs loop from the same start do not match`
  - `distance off by more than 10% does not match`
  - Integration: `matchedActivities returns the run and its repeats oldest first, skipping rides`
- [ ] **Steps 2–5:** run, implement, green, commit `phase3: same-route comparisons`.

### Task 4: Progress engine and goals

**Files:**
- Create: `lib/domain/engines/progress_engine.dart`
- Create: `lib/domain/models/goal.dart`
- Create: `lib/data/repositories/goal_repository.dart`
- Test: `test/engines/progress_engine_test.dart`, `test/integration/goal_repository_test.dart`

**Interfaces:**
- `class ActivityFacts { final DateTime startedAt; final double distanceMeters; final Duration moving; final double elevationGain; final SportType sport; }`, the minimal input built from `ActivityRow`.
- `enum ProgressMetric { distance, time, elevation, count }`
- `enum ProgressRange { oneMonth, threeMonths, sixMonths, yearToDate, oneYear }`
- `class Bucket { final DateTime weekStart; final double value; }`, with weeks starting **Monday**.
- `ProgressEngine` (all static, with `now` injectable):
  - `List<Bucket> weekly(List<ActivityFacts> facts, ProgressMetric m, ProgressRange r, {required DateTime now})`
  - `(double current, double previous) compare(List<ActivityFacts> facts, ProgressMetric m, ProgressRange r, {required DateTime now})`: the same-length window immediately before.
  - `int streakWeeks(List<ActivityFacts> facts, {required DateTime now})`: consecutive Monday-weeks with at least 1 activity. The current week counts if active; otherwise the count starts from last week.
  - `Map<DateTime, List<ActivityFacts>> byDay(List<ActivityFacts> facts, DateTime from, DateTime to)`: for the training log and calendar.
- Goals:
  - `enum GoalPeriod { week, month, year }`
  - `enum GoalMetric { distance, time, runs }`
  - `class Goal { final GoalPeriod period; final GoalMetric metric; final double target; final SportType? sport; }`
  - `GoalProgress ProgressEngine.goalProgress(Goal g, List<ActivityFacts> facts, {required DateTime now})`, returning `{double done, double target, double fraction (clamped 0..1), DateTime periodStart, DateTime periodEnd}`.
- `GoalRepository(AppDatabase)`: `Future<List<Goal>> load()`, `save(List<Goal>)` as JSON under the `user_settings` key `goals`.

- [ ] **Step 1: Write the failing tests:**
  - Weekly buckets with Monday boundaries; empty history gives all zeros.
  - Compare: current vs previous window.
  - Streak: 3 consecutive weeks gives 3; a gap resets it; this week empty but last week active still counts.
  - `byDay` groups correctly.
  - Goal progress for week distance, month time and year runs, and sport filtering.
  - Goals round-trip through the repository.
- [ ] **Steps 2–5:** run, implement, green, commit `phase3: progress engine and goals`.

### Task 5: Best Efforts screen

**Files:**
- Create: `lib/presentation/screens/best_efforts_screen.dart`
- Modify: `lib/data/repositories/activity_repository.dart` (`effortsAtDistance`)
- Test: `test/widget/best_efforts_screen_test.dart`, plus a repository test in `test/integration/records_service_test.dart`

**Interfaces:**
- `Future<List<EffortEntry>> ActivityRepository.effortsAtDistance(double meters)` returns `EffortEntry { activityId, activityName, startedAt, seconds }` for every stored best effort at that distance.
- `BestEffortsScreen({required double initialMeters})`:
  - Distance chips (the ladder entries with data, plus greyed ones without).
  - Tabs **Analysis | Top 10**.
  - Analysis:
    - All-time #1 (gold), #2 and #3.
    - A progression line: the best-so-far time on each effort date.
    - A "Filter by year" chip row.
    - A list grouped by year with medal ranks.
  - Top 10: a ranked list.
  - Empty state: "No {label} yet" with a "Record a run" button (`selectedTabProvider` = `AppTab.record`).
  - Rows open the activity.

- [ ] **Step 1: Write the failing widget tests:** shows the top 3 in order; Top 10 is capped; year filter limits the list; empty state for an unrun distance.
- [ ] **Steps 2–5:** run, implement, green, commit `phase3: best efforts screen`.

### Task 6: Progress tab and Home cards

**Files:**
- Create: `lib/presentation/screens/progress_screen.dart`
- Create: `lib/presentation/screens/training_log_screen.dart`
- Create: `lib/presentation/widgets/progress_chart.dart`, `lib/presentation/widgets/streak_calendar_sheet.dart`, `lib/presentation/widgets/goal_sheet.dart`
- Modify: `lib/presentation/app_shell.dart` (Progress tab now shows `ProgressScreen`)
- Modify: `lib/presentation/screens/home_screen.dart` (streak and goal cards)
- Modify: `lib/application/providers.dart` (`factsProvider`, `goalsProvider`)
- Test: `test/widget/progress_screen_test.dart`, `test/widget/app_shell_test.dart` (update the finder)

**Behaviour:**
- **ProgressScreen sections:**
  - **This week**: distance, time, runs.
  - **Chart**: metric chips (Distance / Time / Elevation / Activities) and range chips (1M / 3M / 6M / YTD / 1Y), plus a "Compare to previous" toggle that overlays the previous window. A summary line like "18.4 km · ▲ 2.1 km vs previous".
  - **Streak card**: "N weeks", which opens the calendar sheet (month grid with run days marked; prev/next month).
  - **Goals**: progress bars; "Add goal" opens the goal sheet (period, metric, target, sport).
  - **Training log**: entry card, opening `TrainingLogScreen` (weeks newest first; 7 day columns; circles sized by duration; tap opens the activity).
  - **Records**: the existing PR list, now opening `BestEffortsScreen`.
- **Home:** a streak card and the first goal's progress card above "Previous session".

- [ ] **Step 1: Write the failing widget tests:**
  - Progress shows this week, the chart and records.
  - Metric chip switches the summary unit.
  - The streak card opens the calendar.
  - Adding a goal shows its progress bar.
  - Training log shows a bubble for each run day.
  - Home shows the streak card.
- [ ] **Steps 2–5:** run, implement, green, commit `phase3: progress tab, training log and home cards`.
