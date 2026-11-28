# Aawara Run — round 3 roadmap

**Status:** draft for Rajat to approve, 2026-11-28. It covers everything suggested after round 2. Decisions marked *(my call)* are defaults you can overturn.
**Starting point:** round 2 (phases 6–10) is on branch `phase-2-tracker`: 537 tests, not yet checked on the S23.
**Rules that still hold:**
- Offline-first, no accounts.
- Our own look and words, never Strava's names or wordmark.
- TDD for every phase, with a plan file per phase written just before it starts.
- Local commits only.

## Order at a glance

| # | Phase | What you get | Size | Needs |
|---|-------|--------------|------|-------|
| 11 | Check round 2 on the phone | Round 2 verified on your S23, bugs fixed | S | Phone connected |
| 12 | Import history | Your whole Strava history (and any GPX/FIT/TCX file) in the app | L | Your Strava export zip |
| 13 | Recording controls | Pause/finish from the lock screen and notification; home-screen widget | M | — |
| 14 | Performance insights | Race predictor, training paces, grade-adjusted pace, pace zones | M | — |
| 15 | Workouts & plans | Interval workouts with voice coaching; 5K/10K plans | L | Phase 14 |
| 16 | Personal segments | Time your favourite stretches; your own leaderboard | M | Better after 12 |
| 17 | Heart rate & Health Connect | HR from a strap or your watch, zones, effort score; runs in Samsung Health | L | Your HR source (Q1) |
| 18 | Routes | Draw or save routes, follow them with off-route alerts | L | Internet for road snapping |
| 19 | Small touches | Weather on runs, weekly summary, year in review | S | Internet for weather |
| — | Later projects | Social, Wear OS app, iOS build | — | Server, watch, Mac |

**Why this order:**
- Import first, because every later feature (predictor, segments, trophies) is better with years of data.
- Recording controls next, because you feel them on every run.
- Insights before workouts, because workout paces come from them.

---

## Phase 11 — Check round 2 on the phone (prerequisite)

- Install over the current app (your data stays) and walk through every round-2 feature:
  - backup to a file (Save-as picker only; no restore over real data);
  - photos;
  - keep screen on;
  - trophies and stats;
  - map styles and replay;
  - the share grid;
  - real-map cards;
  - Copy;
  - making the replay MP4.
- The native video encoder has only been compiled, never run. It's the riskiest item.
- Fix what breaks, with a failing test first where it can be tested.
- **Decision for you:** merge `phase-2-tracker` into `master` after this, and start round 3 on a fresh branch (Q4).

## Phase 12 — Import your history

**What you get**
- **Import a whole Strava archive:** Settings › Import, pick the zip. You see a summary ("1,240 activities, 2019–2026, 38 already here"), then it imports with progress.
- **Import single files:** GPX, FIT or TCX from any app or watch, via the same picker and via Android's "Open with / Share to Aawara Run".
- Records, best efforts, trophies, heatmap, statistics and monthly recaps rebuild over the full history.

**How**
- **Archive format:**
  - `activities.csv` gives name, type, date, description and the file name of each activity's route.
  - `activities/` holds `.gpx`, `.fit.gz` and `.tcx.gz` files.
  - `media/` holds photos, which are attached to their activities.
- **Parsers:**
  - GPX already exists in an exporter form; a reader is added next to it.
  - TCX is read with the `xml` package.
  - FIT uses a **small in-house decoder** *(my call)*: definition and data messages, compressed timestamps, and only the messages we need (record: time, position, altitude, distance, heart rate, cadence; session; lap).
  - `.gz` files are unpacked with the `archive` package, already in use.
- **Sport types:** mapped from Strava's names (Run, Trail Run, Walk, Hike, Ride, …). Anything unknown becomes Workout.
- **Duplicates:** an activity starting within 2 minutes of one already saved, of the same sport, is skipped.
- **Schema v5:**
  - `activities.source` (`recorded` / `imported` / `manual`) and `activities.external_id` so a re-import skips what's already there.
  - Imported points go through the same track builder, so splits and PRs work as for recorded runs.
- **Performance:**
  - Parsing runs in a background isolate, in batches of 25 per transaction, with a progress dialog and cancel.
  - Records are rebuilt once at the end (the existing `rebuildAll` with progress).
- **Activities without GPS** (treadmill, gym) come in as manual activities with their distance and time.

**Tests:**
- Fixtures for each format, including a real FIT file from your export trimmed to a few hundred records.
- A synthetic archive zip.
- Duplicate skipping, unknown sports, missing files, a corrupt file (skipped and reported, the rest still imports), and cancel mid-way.

**Risk:** watch FIT files vary by brand. The decoder must skip unknown messages and fields safely.

## Phase 13 — Recording controls (lock screen, notification, widget)

**What you get**
- While recording, the notification shows distance, time and pace, updated every few seconds.
- It has **Pause / Resume** and **Finish** buttons that work from the lock screen.
- Tapping **Finish** opens the Save screen.
- A **home-screen widget** shows this week's distance, your streak, and a Start button that opens Record.

**How**
- Today the background notification belongs to the geolocator plugin and can't be changed while it's showing.
- **Our own Android foreground service** (`RecordingService`, type location) replaces it *(my call)*:
  - it keeps the app alive while recording;
  - it posts the notification, with public visibility so it shows on the lock screen;
  - button taps come back to Dart through a channel;
  - geolocator keeps delivering GPS points while our service is in the foreground.
  - This is spiked first on the phone, because background limits are where Android surprises.
- **Widget:** a native widget (Android `AppWidgetProvider`) that reads values the app writes after each save. Either the `home_widget` package or a small channel *(decided in the phase plan)*.

**Tests:**
- The notification text and button state come from a pure function of the live stats (unit tested).
- Button commands go into the run controller (widget test with a fake channel).
- The service itself is checked on the phone: lock the screen, pause, resume, finish.

## Phase 14 — Performance insights

**What you get**
- **Race predictor** (Progress tab): predicted 5K, 10K, half and marathon times, from your best efforts of the last 12 weeks, with how each prediction moved over time.
- **Training paces:** easy, marathon, threshold, interval and repetition paces from the same fitness score.
- **Grade-adjusted pace (GAP)** on each run: what your pace would have been on the flat. Shown on hilly runs and on the pace chart.
- **Pace zones:**
  - time in each zone per run;
  - the zones band on the pace chart.

**How (pure engines, all offline)**
- **Fitness score:**
  - Use Daniels' VDOT from the best recent effort *(my call)*.
  - Riegel's formula `T2 = T1 × (D2/D1)^1.06` is shown as a cross-check.
  - Predictions need at least one 3 km+ effort in the window. Otherwise the card explains what's missing.
- **GAP:**
  - Uses Minetti's energy-cost-of-running curve over smoothed elevation.
  - Gradients are clamped to ±30%.
  - Points with poor altitude data are ignored.
- **Zones:** from threshold pace (the VDOT table), editable in Settings.

**Tests:**
- Known VDOT table values.
- Riegel examples.
- GAP on flat (equal to pace), uphill (faster) and downhill.
- Zone time totals equal moving time.

## Phase 15 — Workouts & plans

**What you get**
- **Structured workouts:** build "Warm-up 10 min · 6 × 400 m at interval pace, 90 s rest · Cool-down 10 min", or pick a ready-made one.
- **While running:**
  - voice cues at each step ("Rep 3 of 6, 400 metres, target 4:30");
  - pace guidance ("a bit fast");
  - automatic laps per step.
- **Afterwards:** a reps table with each rep's pace against its target.
- **Plans:**
  - choose 5K or 10K, a race date, and 3 or 4 runs a week; the app lays out the weeks;
  - Home shows "Today: Easy 6 km" or "Rest";
  - a run on the day counts toward it;
  - you can move or skip days.

**How**
- **Model:** workouts are a list of steps (distance or time, plus a target pace range or effort).
- **Step engine:** pure. It drives cues and laps inside the run controller.
- **Plan templates:** fixed week patterns scaled by your training paces (phase 14). Easy runs grow about 10% a week, with a lighter week every 4th week and a taper before race day.
- **Schema:** tables for workouts, plan, and plan days.

**Tests:**
- The step engine with scripted GPS (step changes, cues, pauses inside a rep).
- Plan generation (weeks, taper, rest days).
- Matching runs to plan days.

**Risk:** the run controller is the most complex class. The step engine stays outside it, and the controller only forwards distance and time.

## Phase 16 — Personal segments

**What you get**
- On any run, "Create segment": drag the start and end along the route, as in Crop, and name it.
- Every past and future run that covers it is timed.
- Each segment has a leaderboard of your efforts and a best-time badge on the run ("Segment best: Park hill").
- Segments appear on the activity page and in You › Segments.

**How**
- **Segment:** a stored polyline plus its length.
- **Matching:**
  - Find where a run passes within 25 m of the segment start, then follow it to the end.
  - Each point must stay within 30 m of the segment, and the covered distance must be within ±10% of its length.
  - Times are interpolated at start and end.
  - This reuses the route matcher's geometry helpers.
- **Rematching:** when a segment is created, all activities are rematched in the background with progress.
- **Schema:** tables for segments and segment efforts.

**Tests:** passes, near-misses, reverse direction (not counted), two passes in one run (both counted), a pause inside the segment.

## Phase 17 — Heart rate & Health Connect

**What you get**
- **Live heart rate:** from any Bluetooth chest strap or armband that uses the standard heart-rate profile. Shown on the Record screen and spoken in cues.
- **Heart rate from your watch, after the run:** if your watch syncs to Samsung Health, the heart rate it recorded is pulled from Health Connect and attached to the run.
- **Uses of heart rate:**
  - heart-rate zones (from max heart rate, set in Settings or estimated from age);
  - time in zones;
  - an **effort score** for each run (Banister TRIMP);
  - heart rate on charts and on share cards.
- **Your runs in Health Connect:** saved runs are written there (type, time, distance, calories, route), so Samsung Health and Google Fit see them.

**How**
- **BLE:** `flutter_blue_plus`, Heart Rate service `0x180D`, characteristic `0x2A37`. A "Pair sensor" screen with scan and connect; it reconnects on start.
- **Health Connect:** `health` package (13.1.4 is in the pub cache), with permission declarations and the rationale screen Android requires.
- **Storage:** heart rate sits on GPS points (new nullable column) or in a sample table for imported files. FIT imports (phase 12) fill it too.
- **Permissions:**
  - Bluetooth scan and connect, and Health Connect read/write. You grant them on the phone; I never grant permissions on your behalf.

**Tests:**
- The HR measurement parser (8-bit and 16-bit formats, sensor contact).
- Zones.
- TRIMP.
- Attaching a heart-rate series to a run by time.
- The Health Connect write mapping (fake client).

## Phase 18 — Routes

**What you get**
- **Route builder:** tap points on the map. Choose "follow roads" to snap to footpaths and roads, or draw straight lines. See distance and elevation, then save.
- **"Save as route"** from any activity.
- **Follow a route while recording:**
  - the route is drawn on the live map, with distance remaining;
  - a voice alert sounds after 10 seconds more than 40 m off the route, and again when you're back on it.
- **Route list** in Maps, with share as GPX.

**How**
- **Road snapping:**
  - Uses the public OpenStreetMap foot router at `routing.openstreetmap.de` *(my call)*: no key, fair-use limits, needs internet.
  - Without internet, drawing falls back to straight lines.
  - Elevation comes from the Open-Meteo elevation API when online.
- **Schema:** a routes table.
- **Following:** a pure engine for distance to the route and progress along it, fed by the live track.

**Tests:**
- Snapping requests and responses (fake HTTP).
- The straight-line fallback.
- Off-route detection with scripted GPS (drift, a detour and back, the finish).

## Phase 19 — Small touches

- **Weather on runs:**
  - Temperature, feels-like, humidity, wind and conditions at the start.
  - Fetched from Open-Meteo (no key) after saving when online, and retried later if offline.
  - Shown on the activity page, and optionally on share cards.
- **Weekly summary notification:** Monday morning, "Last week: 4 runs, 23.5 km, +12% vs the week before". Uses `flutter_local_notifications` with `timezone`; off by default *(my call)*.
- **Year in review:** a screen and a set of share cards for the year (totals, best month, longest run, PRs set, trophies earned, top places from the heatmap). Shown from December.

## Later projects (not in round 3)

- **Social:** accounts, feed, kudos-style reactions, comments, clubs, challenges. This needs a server and a privacy design, so it's a separate project.
- **Wear OS app:** record from the watch with phone sync. This is a separate Kotlin app.
- **iOS build:** most of the app is ready. The native parts (sharing, files, video, recording service, widget) need iOS versions, and building needs a Mac with Xcode.

## Questions only you can answer (each has a default)

1. **Heart-rate source:** do you have a Bluetooth chest strap or armband, or only a Galaxy Watch? *Default:* support both; the watch path goes through Health Connect after the run.
2. **Strava export:** can you request the archive now, so phase 12 is built and tested against your real files?
3. **Road snapping** uses a free public server (OpenStreetMap community). Is that acceptable, or should routes stay straight-line only?
4. **Branch:** merge round 2 into `master` after the phone check, and do round 3 on a new branch?
