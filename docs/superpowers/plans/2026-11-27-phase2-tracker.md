# Phase 2 — Tracker Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the recording flow:
- Pick the sport before starting.
- Switch between big numbers and the map while live.
- One big Pause button; when paused, the screen shows "Stopped" with Resume / Finish.
- Auto-pause.
- Audio cues.
- A Save screen that is also the Edit screen. Back resumes the run, and discard asks for confirmation.
- Manual activities.

**Architecture:**
- Two new pure-Dart engines, `AutoPauseDetector` and `AudioCueEngine`, are fed by `RunController._onPoint` and `_emitStats`.
- `RunController.finish` takes the user's `ActivityDetails` and a weight, so it persists sport, notes, shoe and the rest in the same transaction as the analytics.
- The UI no longer saves on "Finish". It pauses and opens `SaveActivityScreen`, and only that screen's Save persists the run.

**Tech Stack:** Flutter 3.44, Riverpod 2.6, Drift 2.28, flutter_tts (existing `VoiceAnnouncer`), flutter_map 7.

**Spec:** `docs/superpowers/specs/2026-11-26-strava-inspired-rebuild-design.md` (Tracker section). Phase 1 ledger: `.superpowers/sdd/2026-11-26-phase1-foundation-shell/progress.md`.

## Global Constraints

- Branch `phase-2-tracker`. Commit locally at the end of each task with message `phase2: <task title>`, and never push.
- `flutter test` must be green and `dart analyze lib test` must show no errors or warnings at the end of every task.
- Use Aawara Run's look only: `AppColors`, `AppText` (fonts: `AppText.display` = BarlowCondensed, `AppText.ui` = Inter). Use no Strava names.
- Domain (`lib/domain/**`) stays pure Dart.
- **Anti-goal (from the spec):** a run must never be lost.
  - Finish must not persist or clear the recording until Save is pressed.
  - Back from Save resumes.
  - Discard needs an in-page confirm.
  - The crash-recovery snapshot keeps running while the Save screen is open.
- **Scope change:** crop moves to Phase 3, because it needs the records-rebuild logic Phase 3 introduces. The spec's phase list is updated in Task 1.

## Review Focus

1. **The app is killed while the Save screen is open.** The 10 s snapshot must still exist, so the run is recoverable. → Task 3 test: snapshot not cleared by `prepareToFinish`.
2. **A GPS fix arrives while auto-paused but the runner hasn't moved (drift under 5 m).** It must stay paused, with no phantom resume. → Task 1 test.
3. **A manual pause while auto-paused, then the runner moves.** It must not auto-resume; a manual pause wins. → Task 3 test.
4. **Ride, Walk and Hike recordings must not create running best efforts or PRs.** → Task 3 test.
5. **Manual activity with zero distance** (yoga, weight training) must save without a pace and without a divide-by-zero. → Task 4 test.

---

### Task 1: Auto-pause and audio-cue engines (pure Dart)

**Files:**
- Create: `lib/domain/engines/auto_pause.dart`
- Create: `lib/domain/engines/audio_cues.dart`
- Modify: `docs/superpowers/specs/2026-11-26-strava-inspired-rebuild-design.md` (phase list: crop moves to Phase 3)
- Test: `test/engines/auto_pause_test.dart`, `test/engines/audio_cues_test.dart`

**Interfaces:**
- Produces: `auto_pause.dart`
  - `class AutoPauseConfig { final double stopSpeedMps; final Duration stopAfter; final double resumeDistanceMeters; final double maxAccuracyMeters; }`
  - `static const run = AutoPauseConfig(stopSpeedMps: 0.5, stopAfter: Duration(seconds: 3), resumeDistanceMeters: 6, maxAccuracyMeters: 25)`
  - `static const ride = AutoPauseConfig(stopSpeedMps: 1.0, stopAfter: Duration(seconds: 3), resumeDistanceMeters: 10, maxAccuracyMeters: 25)`
  - `enum AutoPauseChange { none, paused, resumed }`
  - `class AutoPauseDetector { AutoPauseDetector(this.config); AutoPauseChange add(GpsPoint p); bool get isPaused; void reset(); }`
- Algorithm (not determined by the signatures):
  - Ignore points worse than `maxAccuracyMeters`.
  - **Moving to paused:** keep a window of recent points. If the displacement between the oldest point at least `stopAfter` old and the newest point, divided by that time span, is below `stopSpeedMps`, return `paused`. Anchor at the newest point. Platform `speed` is never used, because it reports 0.0 indoors (README).
  - **Paused to moving:** return `resumed` once a point is at least `resumeDistanceMeters` from the anchor. Then clear the window.
- Produces: `audio_cues.dart`
  - `class AudioCueEngine { AudioCueEngine({required this.intervalMeters, this.useMiles = false}); final double intervalMeters; final bool useMiles; String? update({required double distanceMeters, required Duration moving, required double avgPaceSecondsPerKm, required bool showsSpeed}); void reset(); }`
  - `update` returns a phrase the first time `distanceMeters` crosses each multiple of `intervalMeters`, otherwise null. With `intervalMeters <= 0` it always returns null.
  - Phrase format: `"<distance>. Time <h> hours <m> minutes <s> seconds. Average pace <m> minutes <s> seconds per kilometre."`
    - Distance: "1 kilometre" / "2.5 kilometres", or miles when `useMiles` (interval measured in metres; 1609.344 for a mile).
    - Hours are omitted when 0.
    - When `showsSpeed`, the last sentence is `"Average speed <x> kilometres per hour."` (or miles per hour).
  - `String statusPhrase(RecordingStatus s)` for `enum RecordingStatus { started, paused, autoPaused, resumed, finished }` returns, respectively: "Activity started", "Activity paused", "Auto paused", "Activity resumed", "Activity finished".

- [ ] **Step 1: Write the failing tests:**

```dart
// auto_pause_test.dart (SimRoute + withNoise helpers from test/support/sim_route.dart)
test('steady running never pauses', ...);                // 1 km at 300 s/km → no `paused`
test('standing still for 3 s pauses once', ...);         // run 200 m, then 10 identical-position fixes 1 s apart → exactly one `paused`
test('GPS drift under 5 m while stopped does not resume', ...); // after pause, 30 fixes jittering ±3 m → no `resumed`
test('moving 6 m from the stop point resumes', ...);     // then run 50 m → one `resumed`, isPaused false
test('fixes worse than 25 m accuracy are ignored', ...); // 60 m-accuracy fixes jumping 30 m → state unchanged
test('ride config needs below 1 m/s to pause', ...);     // 0.8 m/s crawl pauses with ride, not with run
// audio_cues_test.dart
test('announces each kilometre exactly once', ...);      // update at 990, 1001, 1500, 2003 → phrases at 1001 and 2003 only
test('half-kilometre interval says 0.5 kilometres', ...); // first phrase starts "0.5 kilometres."
test('phrase includes time and average pace', ...);      // 1000 m, 5:32 moving, 332 s/km → contains "Time 5 minutes 32 seconds" and "Average pace 5 minutes 32 seconds per kilometre"
test('miles mode announces miles and pace per mile', ...);
test('speed sports announce speed instead of pace', ...);// contains "Average speed"
test('interval 0 never announces', ...);
test('status phrases', ...);                             // statusPhrase(RecordingStatus.autoPaused) == 'Auto paused'
```
- [ ] **Step 2: Run** `flutter test test/engines/auto_pause_test.dart test/engines/audio_cues_test.dart`. Expected: FAIL (undefined).
- [ ] **Step 3: Implement both files.** Update the spec's "Phases" list: Phase 2 no longer includes "crop"; Phase 3 adds "crop (uses records rebuild)".
- [ ] **Step 4: Run** the same tests. Expected: PASS. Then `flutter test`: all green.
- [ ] **Step 5: Commit** `phase2: auto-pause and audio-cue engines`.

---

### Task 2: Settings, calories by weight, sport-aware names

**Files:**
- Modify: `lib/application/run_controller.dart` (the `RunSettings` fields only)
- Modify: `lib/data/repositories/settings_repository.dart`
- Modify: `lib/core/utils/formatters.dart` (`Fmt.calories`)
- Create: `lib/domain/models/activity_naming.dart`
- Test: `test/integration/settings_v2_test.dart`, `test/engines/naming_test.dart`

**Interfaces:**
- Produces:
  - `RunSettings` adds:
    - `final bool autoPauseRun` (default `false`)
    - `final bool autoPauseRide` (default `true`)
    - `final double audioCueIntervalMeters` (default `1000`; `0` = off)
    - `final bool announceStatus` (default `true`)
  - `copyWith` handles all four, and `SettingsRepository.load/save` persists them under keys `auto_pause_run`, `auto_pause_ride`, `audio_cue_interval`, `announce_status`.
  - `Fmt.calories(double meters, Duration moving, {double weightKg = 70})`. The MET table is unchanged; `70` is replaced by `weightKg`.
  - `String defaultActivityName(SportType sport, DateTime at)` returns "<Morning|Midday|Afternoon|Evening|Night> <label>":
    - Morning: hour < 11
    - Midday: < 15
    - Afternoon: < 19
    - Evening: < 22
    - Night otherwise
    - Label: "Run", "Trail Run", "Walk", "Hike", "Ride"; other sports use `sport.label`. Example: `defaultActivityName(SportType.ride, 07:30)` → "Morning Ride".

- [ ] **Step 1: Write the failing tests:**

```dart
test('new settings default to run off, ride on, 1 km cues, status on', ...);
test('new settings round-trip through SettingsRepository', ...); // autoPauseRun true, interval 500, announceStatus false
test('calories scale with weight', ...); // calories(5000, 30 min, weightKg: 100) > calories(5000, 30 min, weightKg: 50); default == weightKg: 70
test('default names follow the time of day and sport', ...);
  // run 06:00 → 'Morning Run'; ride 12:00 → 'Midday Ride'; walk 17:00 → 'Afternoon Walk'; hike 20:00 → 'Evening Hike'; yoga 23:00 → 'Night Yoga'
```
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test`. Expected: all green.
- [ ] **Step 5: Commit** `phase2: settings, weight-based calories, sport names`.

---

### Task 3: RunController — sport, auto-pause, cues, and finish with details

**Files:**
- Modify: `lib/application/run_controller.dart`
- Modify: `lib/data/repositories/activity_repository.dart` (`saveCompleted` takes details)
- Modify: `lib/domain/models/activity.dart` (`LiveStats.isAutoPaused`, `LiveStats.sport`)
- Modify: `lib/data/voice/voice_announcer.dart` (add `Future<void> speak(String text)`)
- Test: `test/integration/run_controller_v2_test.dart`

**Interfaces:**
- Consumes: Task 1 engines, Task 2 settings and `defaultActivityName`, Phase 1 `ActivityDetails` / `SportType`.
- Produces:
  - `start(LocationSource source, {bool? autoLoopDetection, SportType sport = SportType.run})`
  - `SportType get sport`
  - `bool get isAutoPaused`
  - `LiveStats` gains `final bool isAutoPaused` and `final SportType sport`. `isPaused` stays true for both manual and auto pause.
  - `void prepareToFinish()`: pauses if needed and sets `isAwaitingSave`. It does **not** stop GPS, cancel the snapshot timer, or clear the active session.
  - `bool get isAwaitingSave`.
  - `resume()` also clears `isAwaitingSave`.
  - `Future<String?> finish({ActivityDetails? details, double? weightKg})`:
    - The name comes from `details?.name` when non-blank, else `defaultActivityName(sport, endedAt)`.
    - PR and best-effort computation happens only when `sport.countsTowardRunRecords`.
    - Calories use `weightKg ?? 70`.
    - `saveCompleted(..., details: ...)` writes sportType, description, privateNotes, tag, perceivedEffort, gearId and the hide values in the same transaction.
  - `saveCompleted` gains `ActivityDetails? details` (null keeps today's behaviour, with sport `run`).
- Behaviour:
  - **Auto-pause:**
    - Enabled when `(sport.showsSpeed ? settings.autoPauseRide : settings.autoPauseRun)`. The detector is `AutoPauseConfig.ride` for speed sports, else `run`.
    - `_onPoint` feeds the detector before the paused early-return.
    - `paused` → auto-pause (same clock freeze as `pause()`; sets `_autoPaused`).
    - `resumed` → `resume()` only if the pause was automatic.
    - A manual `pause()` while auto-paused converts it to a manual pause, so the detector can't resume it.
  - **Cues:**
    - `_emitStats` calls `AudioCueEngine.update(...)` when voice is enabled and speaks any phrase.
    - With `announceStatus`, it speaks `statusPhrase` on start, pause, auto-pause, resume and finish.
    - When the distance cue interval is greater than 0, milestone speech is suppressed except for PR milestones, so you never hear "1 kilometre" twice.

- [ ] **Step 1: Write the failing tests** (pattern: `best_efforts_test.dart` `_ScriptedSource` + in-memory DB):

```dart
test('ride recording saves sport ride and creates no best efforts or PRs', ...);
test('finish with details persists name, sport, tag, effort, notes, gear and hide values', ...);
test('blank name uses the sport-aware default', ...);           // ride at 07:00 → 'Morning Ride'
test('calories use the weight passed to finish', ...);          // 100 kg > 50 kg for the same track
test('prepareToFinish pauses, keeps recording and keeps the recovery snapshot', ...);
  // after prepareToFinish: isRecording true, isPaused true, isAwaitingSave true; persistActiveSession() still stores; a resume() clears isAwaitingSave
test('auto-pause pauses on a stop and resumes on movement', ...);   // autoPauseRun true; scripted stop 10 s then move → isAutoPaused true then false; moving time excludes the stop
test('manual pause during auto-pause is not auto-resumed', ...);
test('auto-pause stays off for runs by default', ...);
```
- [ ] **Step 2: Run** `flutter test test/integration/run_controller_v2_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** Keep every existing `run_controller_test.dart` expectation passing; `finish()` with no arguments must behave as before.
- [ ] **Step 4: Run** `flutter test`. Expected: all green.
- [ ] **Step 5: Commit** `phase2: controller sport, auto-pause, cues, finish with details`.

---

### Task 4: Manual activities (repository)

**Files:**
- Modify: `lib/data/repositories/activity_repository.dart`
- Test: `test/integration/manual_activity_test.dart`

**Interfaces:**
- Produces: `Future<String> saveManual({required ActivityDetails details, required DateTime startedAt, required Duration duration, double distanceMeters = 0, double? weightKg})`.
  - It inserts an activity with `isManual = true`, `elapsedMs = movingMs = duration`, and `endedAt = startedAt + duration`.
  - `avgPaceSecondsPerKm` = `duration / km`, or 0 when the distance is 0. `avgSpeedKmh` is set the same way.
  - Calories come from `Fmt.calories` with the weight.
  - There are no GPS points, splits or best efforts.
  - Validation throws `ArgumentError`:
    - duration must be at least 1 s;
    - `distanceMeters` must be between 0 and 1,000,000;
    - `startedAt` must not be in the future (more than 5 minutes ahead).
  - A blank name falls back to `defaultActivityName`.

- [ ] **Step 1: Write the failing tests:**

```dart
test('manual run stores distance, time, pace and isManual', ...);  // 5000 m in 30:00 → pace 360 s/km
test('zero-distance yoga saves with no pace and no crash', ...);    // pace 0, speed 0, calories ≥ 0
test('rejects zero duration, negative distance and future start', ...);
test('manual activities appear in activities and are skipped by allTracks', ...);
```
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test`. Expected: all green.
- [ ] **Step 5: Commit** `phase2: manual activities`.

---

### Task 5: Save / Edit activity screen

**Files:**
- Create: `lib/presentation/screens/save_activity_screen.dart`
- Create: `lib/presentation/widgets/sport_picker_sheet.dart`
- Modify: `lib/presentation/screens/activity_detail_screen.dart` (Edit action)
- Test: `test/widget/save_activity_screen_test.dart`

**Interfaces:**
- Consumes: `runControllerProvider` (`prepareToFinish`, `resume`, `finish`, `discard`), `ActivityRepository.updateDetails/detailsFor`, `shoesProvider`, `GearRepository.defaultShoe`, `profileProvider`.
- Produces:
  - `SaveActivityScreen.newRecording()` and `SaveActivityScreen.edit({required String activityId})`.
  - `Future<SportType?> showSportPicker(BuildContext context, {SportType? selected, bool gpsOnly = false})`: a bottom sheet with a search field, grouped by `SportCategory`, labelled Foot, Cycling, Fitness, Water, Other.
- UI (top to bottom):
  - Title field, hinted with the default name.
  - Description field: "How did it go?"
  - Sport row, which opens the picker.
  - Tag chips (`ActivityTag`, single-select, tap again to clear).
  - "How hard was it?" slider from 1 to 10, with a caption under it: 1–3 Easy, 4–6 Moderate, 7–8 Hard, 9–10 Max effort. There's a "Clear" link.
  - Private notes field, captioned "Only you can see these".
  - Shoe dropdown: active shoes plus "No shoe", preselecting the default shoe for new recordings.
  - Privacy: "Hide the start of my route" and "Hide the end of my route", each a slider 0–1000 m in 50 m steps, with the caption "Hidden on share images".
- **New recording:**
  - The primary button "Save activity" calls `finish(details:, weightKg: profile.weightKg)`, then `pushReplacement` to `RunSummaryScreen(activityId:)`.
  - "Discard activity" shows an inline confirm card ("Permanently discard this activity?" with Cancel / Discard). Discard calls `discard()`, pops, and sets `selectedTabProvider` to `AppTab.home`.
  - The system back button and the app-bar back both call `resume()` and pop (`PopScope`).
- **Edit:** the primary button "Save changes" calls `updateDetails` and pops. Back pops without saving.
- **ActivityDetailScreen:** add an Edit icon (`Icons.edit_outlined`, tooltip "Edit activity") next to the existing export control, opening `SaveActivityScreen.edit`.

- [ ] **Step 1: Write the failing widget tests** (in-memory DB, `runAsync` helpers as in `you_screen_test.dart`; for new-recording tests, start a run with a scripted source that emits a short track, then call `prepareToFinish()`):

```dart
testWidgets('back from a new recording resumes the run', ...);        // isPaused false, isAwaitingSave false, still recording
testWidgets('discard needs the inline confirm', ...);                 // first tap shows 'Permanently discard this activity?', still recording; Discard → not recording, no activity saved
testWidgets('save persists the chosen details', ...);                 // title 'Track session', tag Workout, effort 7, notes → detailsFor(id) matches
testWidgets('the default shoe is preselected', ...);
testWidgets('edit mode loads and saves changes', ...);                // existing activity name → change → detailsFor reflects
testWidgets('sport picker search filters to matching sports', ...);   // type 'rid' → Ride, Mountain Bike Ride … visible, Yoga not
```
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test`. Expected: all green.
- [ ] **Step 5: Commit** `phase2: save and edit activity screen`.

---

### Task 6: Record screen redesign

**Files:**
- Modify: `lib/presentation/screens/run_screen.dart`
- Test: `test/widget/record_screen_test.dart`

**Interfaces:**
- Consumes: Tasks 2, 3 and 5.

**Behaviour:**
- **Idle:**
  - Add a **sport chip** at the top ("Run ▾", opens `showSportPicker(gpsOnly: true)`).
  - Add an **audio cue chip** ("Cues: every 1 km" / "every 0.5 km" / "off"). Tapping it cycles 1000 → 500 → 0 and saves to settings.
  - The existing GPS status, loop-mode selector and START RUN stay. Start passes the chosen sport through `startRunWith`/`startRun`; add an optional `SportType sport = SportType.run` parameter to both.
- **Active:**
  - A segmented toggle **Stats | Map** at the top.
    - Stats: the existing hero, secondary stats and splits. Pace is replaced by speed (km/h) for sports with `showsSpeed`.
    - Map: the existing `RouteMapView` with `followLatest: true` filling the space, plus a compact card with Time, Pace or Speed, and Distance.
  - Status bar: "RECORDING", or "AUTO-PAUSED" (warning colour) when auto-paused, or "STOPPED" when manually paused.
  - **Bottom controls:**
    - While running: a single wide **Pause** button, plus a small Lap/Loop button beside it as today.
    - While paused: two buttons, **Resume** (lime) and **Finish**.
    - Finish calls `prepareToFinish()` and pushes `SaveActivityScreen.newRecording()`. The old confirm dialog is removed, because the Save screen now owns discard and back.

- [ ] **Step 1: Write the failing widget tests:**

```dart
testWidgets('idle shows the sport chip and cycles audio cues', ...);   // tap cue chip: 'every 1 km' → 'every 0.5 km' → 'off'; settings persisted
testWidgets('running shows a single Pause; paused shows Resume and Finish', ...);
testWidgets('Stats/Map toggle switches the live view', ...);           // find.byType(RouteMapView) only after tapping 'Map'
testWidgets('Finish opens the Save screen without stopping the recording', ...); // isRecording true, isAwaitingSave true
testWidgets('auto-paused shows AUTO-PAUSED', ...);
```
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Keep `start_refusal_ui_test.dart` and `app_shell_test.dart` green; update their finders only if a label they rely on changed, and note it in the ledger.
- [ ] **Step 4: Run** `flutter test`. Expected: all green.
- [ ] **Step 5: Commit** `phase2: record screen redesign`.

---

### Task 7: Manual activity screen and entry points

**Files:**
- Create: `lib/presentation/screens/manual_activity_screen.dart`
- Modify: `lib/presentation/screens/home_screen.dart` (header "+" action)
- Modify: `lib/presentation/screens/you_screen.dart` (an "Add manual activity" button above the Activities list)
- Test: `test/widget/manual_activity_screen_test.dart`

**Interfaces:**
- Consumes: `ActivityRepository.saveManual` (Task 4), `showSportPicker` (Task 5), `profileProvider`.
- UI:
  - Sport (picker), title (hint: default name), date picker (default today), start-time picker (default now minus the duration).
  - Duration fields: h / m / s numeric fields.
  - Distance field, in km or mi per settings; hidden for sports where `!recordsWithGps`.
  - Live "Pace" or "Speed" preview line.
  - Description, effort slider, and private notes, reusing the Task 5 widgets.
  - "Save activity" → `saveManual` → pop.
  - Inline errors:
    - "Enter a duration"
    - "Distance must be between 0 and 1000 km"
    - "Start time can't be in the future"

- [ ] **Step 1: Write the failing widget tests:**

```dart
testWidgets('entering 5 km in 30:00 previews 6:00 /km and saves', ...);
testWidgets('yoga hides distance and saves with duration only', ...);
testWidgets('zero duration shows "Enter a duration"', ...);
testWidgets('You tab has an "Add manual activity" button that opens the form', ...);
```
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test`. Expected: all green.
- [ ] **Step 5: Commit** `phase2: manual activity screen`.

---

## Phase checkpoint
- `flutter test` green, `dart analyze lib test` clean, `flutter build apk --debug` succeeds.
- On the S23 (when connected), check by hand:
  - Pick Walk and start.
  - Toggle between Map and Stats.
  - Stand still with auto-pause on and confirm it pauses.
  - Pause, then Finish: the Save screen opens. Press Back and confirm the run resumes. Finish again, set the details, and Save: the summary shows them.
  - Add a manual yoga session.
