# Aawara Run

An offline-first GPS activity tracker with rolling-distance personal records,
progress tracking, and share cards for Instagram Stories and WhatsApp. No
account, no cloud, no network required.

Five tabs: **Home · Maps · Record · Progress · You**.

Built with Flutter, Drift (SQLite), and Riverpod.

---

## Quick start

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Run the tests:

```bash
flutter test
```

Build for the web (used for UI verification during development):

```bash
flutter build web --release
```

---

## Architecture

Clean layering with a strict dependency direction — presentation depends on
application, application depends on domain and data, domain depends on nothing
but Dart.

```
lib/
├── core/                     # Cross-cutting: theme, geo math, formatters
│   ├── theme/app_theme.dart  # Design tokens + ThemeData
│   └── utils/
│       ├── geo.dart          # Haversine, bearing, interpolation
│       └── formatters.dart   # Pace/duration/distance formatting
│
├── domain/                   # Pure Dart. No Flutter, no I/O.
│   ├── models/
│   │   ├── gps_point.dart    # GpsPoint, TrackPoint, DistanceCrossing
│   │   ├── activity.dart     # RunSplit, Milestone, Lap, Loop, PR, LiveStats
│   │   └── distances.dart    # Milestone ladder + PR distance definitions
│   └── engines/
│       ├── gps_filter.dart   # Streaming outlier/drift rejection
│       ├── track_builder.dart# Cumulative distance, moving time, interpolation
│       ├── splits_engine.dart# Fixed km/mile splits
│       ├── milestone_engine.dart
│       ├── pr_engine.dart    # Rolling-distance PRs (two-pointer)
│       └── loop_detector.dart# Loop state machine
│
├── data/
│   ├── database/             # Drift schema + generated DAOs
│   ├── repositories/         # Activity, PR, settings persistence
│   ├── location/             # Device GPS source
│   └── export/               # GPX import/export
│
├── application/
│   ├── run_controller.dart   # Orchestrates a recording session
│   └── providers.dart        # Riverpod graph
│
└── presentation/
    ├── app_shell.dart        # Bottom navigation
    ├── screens/              # Home, Run, Records, History, Summary, Settings
    └── widgets/              # Cards, charts, route map
```

### Why the engines are separate

Every analytics engine is a plain Dart class with no Flutter dependency. That
means the entire correctness surface — distance, splits, PRs, loops — is
testable with simulated GPS routes and no device, emulator, or widget tree.

---

## Database schema

Eleven tables, normalised, with foreign keys and cascade deletes. Schema
version 3, with migrations verified by `drift_dev` snapshots in
`drift_schemas/`.

```
activities ──┬── gps_points        (raw, append-only)
             ├── splits            (km and mi, distinguished by `unit`)
             ├── laps              (manual)
             ├── loops             (auto + manual)
             ├── milestones        (crossings)
             └── best_efforts      (every rolling effort, with its rank)

gear                      (shoes: mileage, alert distance, retired)
personal_records          (current best per distance, unique on distance)
personal_record_history   (append-only change log)
user_settings             (key/value; also profile and goals as JSON)
```

Activities also carry sport type, description, private notes, tag, perceived
effort, gear, a manual-entry flag, and the hide-start/hide-end distances used
to trim shared routes.

Key decisions:

- **Raw GPS is never mutated.** `gps_points` stores every accepted fix with
  its cumulative distance and moving time. Every statistic is reproducible
  from this table alone.
- **Analytics are derived, not authoritative.** Splits, loops and milestones
  are cached for fast list rendering but can always be recomputed.
- **PR updates are transactional.** `applyEfforts` writes the record and its
  history row in one transaction, so a crash cannot desynchronise them.
- **Cascade deletes.** Deleting an activity removes its points, splits, laps,
  loops and milestones via `ON DELETE CASCADE`.

---

## GPS tracking strategy

### Sampling

**1 Hz with no distance filter** — the same cadence Strava and Garmin-class
apps use.

A distance filter looks attractive for battery, but it starves the track: the
OS withholds fixes until the runner has moved the threshold, so corners get
chorded and short intervals are lost. That systematically *under*-records
distance and therefore over-states pace.

### Filtering (`GpsFilter`)

Points are evaluated in order and classified:

| Verdict | Meaning |
|---|---|
| `accepted` | Contributes distance |
| `acceptedStationary` | Position update, no distance (drift) |
| `rejectedAccuracy` | Worse than 65 m — discarded |
| `rejectedJump` | Implied speed > 12 m/s — discarded |
| `rejectedDuplicate` | Same coordinate or non-monotonic timestamp |

Three safeguards matter most:

1. **Jump confirmation.** A single wild fix is rejected. Two consecutive
   samples that agree with each other are required before a large jump is
   believed — which is what happens when GPS resumes after a tunnel.
2. **Noise floor.** Displacement below 4 m is treated as GPS noise and
   batched, not discarded. Once the runner clears the floor, the *full*
   displacement from the anchor is credited. This suppresses jitter without
   ever losing real distance — the previous implementation dropped the batched
   segment and under-recorded by up to 50%.

   The gate deliberately ignores the platform speed: `geolocator` reports
   `0.0` whenever Doppler is unavailable, which is common indoors and on some
   chipsets. Trusting it alone silently discarded genuine movement.
3. **Slow movement is preserved.** The stationary test requires *both* low
   speed and a small radius. Walking at 1.2 m/s is recorded normally.

### Distance and time

Haversine per segment, accumulated in `TrackBuilder`. Moving time excludes
gaps longer than 20 s (pauses, signal loss). Elevation gain low-passes raw
altitude and only credits a climb once the smoothed value rises 2 m above the
last anchor, so barometric jitter does not inflate climb.

### Interpolation

`TrackBuilder.crossingAt(distance)` binary-searches the track and linearly
interpolates both the timestamp and the coordinate at the exact distance
boundary. Every split, milestone and PR boundary uses this, which is why a
1 km split is accurate to the sample interval rather than snapping to the
nearest GPS fix.

---

## Rolling-distance PR algorithm

A "fastest 1 km" is **not** the first kilometre, and not any kilometre-aligned
segment. It is the fastest contiguous 1 km anywhere in the activity.

### Algorithm

Given cumulative distances `c[0..n-1]` and moving times `m[0..n-1]`:

1. **Two-pointer sweep.** For each start index `i`, advance `j` until
   `c[j] - c[i] >= D`. Because `c` is monotonically non-decreasing, `j` never
   moves backwards — **O(n)** per distance instead of O(n²).
2. **Exact end boundary.** The window ends at `c[i] + D`, which rarely lands on
   a sample. Interpolate the end time between `j-1` and `j`:
   `t = m[j-1] + (m[j] - m[j-1]) * (c[i] + D - c[j-1]) / (c[j] - c[j-1])`.
3. **Minimum.** Track the smallest `t - m[i]` across all `i`.

Linear time means the engine can re-run on every GPS update without stalling
the UI, which is what makes live PR comparison possible.

### GPS-quality safeguards

A false PR is worse than a missed one, so a candidate is rejected when:

- its implied pace is faster than 2:30/km (physiological impossibility),
- the window contains fewer than 4 samples,
- the window's mean horizontal accuracy is worse than 35 m.

### Live comparison

For each configured distance, the trailing `D` metres ending at the latest
sample is compared against the stored PR. When the effort is still in
progress, the elapsed time is projected to the full distance and compared
against PR pace. The UI shows `-7s` (ahead) or `+12s` (behind).

---

## Automatic loop detection

### State machine

```
WAITING_FOR_DEPARTURE
  └─ distance from start > radius × 1.6 ──▶ OUTSIDE_START_RADIUS

OUTSIDE_START_RADIUS
  ├─ max distance from start < minDepartureMeters ──▶ (stay)
  ├─ loop distance < minLoopDistanceMeters ──▶ (stay)
  └─ distance from start < radius ──▶ APPROACHING_START

APPROACHING_START
  ├─ distance from start > radius × 1.6 ──▶ OUTSIDE_START_RADIUS (bounced)
  ├─ accuracy poor / stationary ──▶ (stay, reset streak)
  ├─ heading not toward start ──▶ (stay, reset streak)
  ├─ in-radius streak < confirmSamples ──▶ (stay)
  └─ in-radius streak >= confirmSamples ──▶ LOOP_CONFIRMED

LOOP_CONFIRMED
  └─ immediately re-arm ──▶ OUTSIDE_START_RADIUS (new loop origin)
```

### False-positive defences

| Defence | Prevents |
|---|---|
| **Hysteresis** (exit at `radius × 1.6`) | Oscillation while loitering on the boundary |
| **Departure gate** (100 m) | A loop that never really left |
| **Distance gate** (200 m) | Tiny circles and GPS drift |
| **Multi-sample confirmation** (3 fixes) | A single drifted fix closing a loop |
| **Accuracy gate** (25 m) | Poor fixes near the start |
| **Stationary gate** (0.8 m/s) | Standing at the start line |
| **Trajectory gate** (heading within 90° of start) | Clipping the radius while travelling away |

Defaults: 20 m radius, 200 m minimum loop, 100 m minimum departure, 3
confirmations. The radius is adjustable from **1 m to 60 m** in Settings — a
1 m radius is useful for tight track or park loops where a 10 m default would
never trigger.

Loops are independent of km/mile splits — a loop boundary never merges with a
split boundary.

### Per-run loop mode

Loop counting is chosen **at the start of each run**, not only in Settings:

- **Automatic** — the state machine runs and records every loop it confirms.
- **Manual** — detection is disabled entirely. The LOOP button becomes the
  primary lime action (as in Strava) and each tap closes a loop.

The choice is per-run and overrides the persisted preference for that session
only. Changing the global setting mid-run cannot flip the mode underneath the
runner. The active screen shows `AUTO` or `MANUAL` in the status bar so the
mode is never ambiguous.

---

## Screens

| Tab / screen | Contents |
|---|---|
| **Home** | Greeting, weekly volume, quick start, current streak, first goal, recent activities, "+" for a manual entry |
| **Maps** | Heatmap of every recorded track on the cached tile stack; tap a track to open it |
| **Record** | Sport picker (16 sports), voice-cue chip, live Stats/Map views, auto-pause, laps and loops, Pause → Resume/Finish |
| **Save / Edit** | Title, description, private notes, sport, tag, perceived effort, shoe, hide-start/end distances; Discard needs a confirm |
| **Progress** | This week; weekly chart (distance / time / elevation / activities over 1M–1Y, with compare to previous); streak calendar; goals; training log; monthly recap; personal records |
| **Best Efforts** | Per distance: podium, best-over-time chart, year filter, top 10, share the PR |
| **You** | Profile (name, photo, weight), activities with search and filters, shoes, settings |
| **Activity detail** | Map with achievement badges, stats, results with all-time ranks, same-route comparison, splits, pace and elevation charts, laps and loops; Edit, Crop, Share |
| **Share** | Ten card designs, clear / photo / dark background, name toggle; Story, WhatsApp, More, Save, GPX |
| **Settings** | Units, Recording, Voice and alerts, Map, Records, About |

---

## Recording

- **Sports.** Run, trail run, walk, hike, wheelchair, ride (four kinds),
  workout, weight training, HIIT, yoga, elliptical, stair stepper and swim.
  GPS sports record a track; the others record time only.
- **Auto-pause.** Off by default for runs and on for rides, both set in
  Settings. The screen shows AUTO-PAUSED, and paused time is excluded.
- **Voice cues.** Every 0.5, 1 or 2 km, plus optional pause and resume
  announcements.
- **Finish → Save.** Back from Save resumes the run. Discard asks to confirm.
  An empty title gets a name like "Morning Run".
- **Manual entries.** Use "+" on Home or "Add manual activity" on You.
- **Crop.** Trim the start or end of a recorded track. The summary and splits
  are recomputed and records are rebuilt.

## Progress and records

- **PR ladder.** 400 m, ½ mile, 1K, 1 mile, 2K, 3K, 2 miles, 5K, 10K, 15K,
  10 miles, 20K, half marathon, 30K and marathon, plus your custom distances.
- **Records are rebuilt** from stored track points in each of these cases:
  - after a crop;
  - when a run is deleted (its PR falls back to the next best);
  - when a run's sport changes, for example from run to ride;
  - from Settings › Rebuild records.
- **Same route.** Runs whose endpoints, length and path match are compared
  on the activity page.
- **Goals.** Weekly, monthly or yearly targets for distance, time or
  activity count, optionally for one sport. They're stored in
  `user_settings`.

## Sharing

- **Cards are 1080×1920 PNGs.** They are laid out at 360×640 and captured
  at 3× from a `RepaintBoundary`. The designs are:
  - stats line, stats grid, route + stats, route only;
  - PR medal, splits;
  - ticket, stat chips;
  - map card and story, which fill the frame;
  - the others are transparent stickers.
- **Privacy.** Every card draws the route after trimming the activity's
  hide-start and hide-end distances (`visibleRoute`). The map card draws an
  abstract grid, not map tiles, so it can't reveal the area around home.
- **Photo background.** Pick a photo, then drag and pinch the card over it.
- **Targets** go through `ShareService`:
  - **Instagram Story** and **WhatsApp** use the Android `aawara/share`
    channel in `MainActivity`, with files exposed through a `FileProvider`;
  - **Save** writes to MediaStore under `Pictures/Aawara Run`;
  - **More** uses `share_plus`.
  - If a target app is missing, or the platform has no channel (iOS),
    sharing falls back to the share sheet.
- **Instagram and the Facebook App ID.** Instagram's direct "add to story"
  intent needs a Facebook App ID. Without one (the default, in
  `lib/core/config/share_config.dart`), the Story button opens Instagram's
  own share menu, where Story is one of the options. Adding an ID makes
  transparent cards open as movable stickers in the story editor.
- **Monthly recap.** A full-frame story for any month, with switches for the
  profile and for the comparison with the month before.
- **GPX.** The share screen also exports the full track as a `.gpx` file.

---

## Activity detail

Modelled on Strava's activity view:

- **Full-bleed map** with floating back, crop, edit and share controls and achievement pills
  anchored over the route (`Fastest 5K`, `2nd fastest 2 mile`).
- **PR banner** — gold trophy, "Your fastest 5K ever!", and the improvement
  delta.
- **Stat grid** — distance, avg pace, moving time, elevation gain, calories,
  max elevation in a two-column layout.
- **Results** — every best effort with its all-time rank, pace, and a caption
  (`New best of all-time!`, `New 2nd best of all-time!`).
- **Splits** — proportional bar chart with a per-split elevation column.
- **Pace chart** — filled area with gridlines, axis labels, and a dashed
  average line. The y-axis is inverted so faster reads higher, and a 30 s
  minimum range keeps the labels distinguishable on a steady run.
- **Elevation chart** — same treatment, with gain/max/min rows beneath.

### Best efforts and ranks

`best_efforts` records what each activity achieved, separate from
`personal_records` (which holds only the current best per distance). Rank 1
means an all-time best; the caption and trophy colour follow from it.

Ranks are computed by counting stored efforts at the same distance that were
faster, so a slower run still places 2nd or 3rd. Anything outside the top three
is stored unranked rather than mislabelled as a best.

`ResultsSection` is shared by the activity detail and post-run summary screens
so both show the same ranks and captions.

Activities saved before schema v2 have zeros in the newer stat columns, so the
detail screen recomputes max elevation, peak speed and fastest split from the
stored GPS points rather than showing a misleading zero.

## Starting a run

Starting a run uses **real device GPS only**. There is no simulated fallback:
an earlier build silently substituted a scripted route when location was
unavailable, which made a broken GPS look like a working run — the timer moved,
the map drew a loop, and every number was fiction.

If location is not usable the start is refused and the reason is shown:

| Condition | Message |
|---|---|
| Permission denied | "Location permission is required to record a run…" |
| Location switched off | "Location services are turned off…" |

Permission round-trips are bounded (15 s) so an unanswered prompt cannot leave
the start button looking dead.

## Units

Both split sets are **always computed and stored**, regardless of the preferred
unit. The preference only decides which tab opens first:

- Every activity stores km splits *and* mile splits.
- The splits table has KM / MI tabs on both the summary and detail screens, so
  you can inspect either unit at any time.
- PR distances and milestones include both km and mile thresholds (1K, 1MI,
  2K, 3K, 2MI, 5K, 10K) independent of the display preference.
- Pace is stored canonically as seconds per kilometre; the formatter converts
  for display, so switching units never mutates stored data.

## Testing

394 tests. Engine and integration suites are driven by deterministic simulated
GPS routes with known distances and timestamps. Widget tests run at the
Galaxy S23's width (1080×2316 at 2.8×, about 385 dp), so layout overflows on
a real phone fail the suite.

The original engine suites are listed below. Later suites cover:
- the schema migration;
- auto-pause and audio cues;
- save and edit;
- manual entries;
- crop and the records rebuild;
- route matching;
- the progress engine and goals;
- the Progress, Best Efforts, You and Settings screens;
- route privacy, share data, card rendering and capture;
- the share service fallbacks;
- the share screen;
- the monthly recap;
- activity filters.

| Suite | Covers |
|---|---|
| `track_test.dart` | Haversine, bearings, distance accuracy (1/5/10 km), interpolation, jump rejection, stationary drift, slow walking, signal outage, duplicates, pause, elevation hysteresis |
| `analytics_test.dart` | km and mile splits, partial splits, fastest/slowest, milestone ordering and immediacy, whole-km expansion, rolling PRs, PR between split boundaries, mile PR inside a longer run, implausible-pace rejection, live comparison ahead/behind, consistency |
| `loop_test.dart` | Single loop, consecutive loops, different loop lengths, per-loop pace, analytics; **false positives**: straight out-and-back, passing near start without closing, drift at start, too-short loop, insufficient departure, poor accuracy, stationary at start; config, manual fallback, state transitions |
| `gpx_test.dart` | Valid GPX 1.1, point count, coordinate round-trip, distance reconstruction, empty track |
| `run_controller_test.dart` | End-to-end recording, persistence of all analytics, raw point reproducibility, PR creation and improvement across runs, pause, manual lap, loop persistence, discard, cascade delete, rename |
| `recovery_test.dart` | Snapshot persistence, rebuild from snapshot, snapshot cleared on finish and discard, custom PR distances, no duplicate defaults |
| `loop_mode_test.dart` | Auto mode detects loops; manual mode never auto-detects even on a perfect circle; manual LOOP button records and persists; per-run choice overrides the preference; mid-run settings changes do not flip the mode |
| `maps_test.dart` | Tile URL templating (both `{z}/{x}/{y}` and Esri's `{z}/{y}/{x}`), subdomain cycling, every bundled source yields a valid https URL, style→source mapping, overlay colour contrast, map settings persistence and unknown-style fallback |
| `route_map_view_test.dart` | Offline renderer for 0/1 points, tile map for a real track, requested source is used, gesture flags, glow+core polylines, start/finish markers |
| `tile_cache_test.dart` | Tile enumeration math: bounded sets, zoom coverage, valid coordinate ranges, hard cap, no duplicates, centre tile inclusion, equator/high-latitude safety |
| `prefetch_test.dart` | Every tile requested, monotonic progress, failures counted without aborting, correct source template, empty set |
| `prefetch_store_test.dart` | Tiles actually written to the store, second download served from cache, failed tiles not persisted, entries queryable by provider path |
| `units_test.dart` | Both split sets computed from one track, mile splits longer than km, pace conversion (5:00/km = 8:03/mi), distance/label formatting, PR ladder covers both units, loop radius 1 m and fractional values persist |
| `splits_table_test.dart` | KM/MI tabs render the right set, switching works in both directions, empty state, mile tab has fewer rows |
| `settings_slider_test.dart` | Loop radius slider min is 1 m (not 10 m), max 60 m, dragging to the left yields 1 m, value persists to the database, default is 20 m |
| `start_flow_test.dart` | `isRecording` flips immediately on `start()`, elapsed ticks with no GPS fix, elapsed ticks while the source is still starting (permission prompt), clock freezes on pause and resumes, double-start is ignored |
| `gps_accuracy_test.dart` | Full distance recorded at 1 Hz with platform speed `0.0`/null/correct, slow walk and fast run, 2 Hz, <2% error across 1.5–5.5 m/s, drift still suppressed, 3 m/s never classified stationary, jump and accuracy rejection |
| `prefetch_retry_test.dart` | Transient failures recovered by retry, gives up after `maxRetries`, empty 200 body treated as failure and evicted from cache, progress completes when everything fails |
| `start_refusal_test.dart` | Denied permission refuses and records nothing, services-off reported distinctly, granted permission starts real recording, second start is a no-op |
| `start_refusal_ui_test.dart` | The refusal message reaches the screen and the screen stays idle |
| `best_efforts_test.dart` | First run ranks all efforts as all-time bests, a slower run ranks 2nd, efforts outside the top three are unranked, faster run ranks with improvement, ordering, max/min elevation recorded, fastest split recorded, avg elapsed pace slower than moving pace |

---

## Platform notes

### Background recording

- **Android**: `ACCESS_BACKGROUND_LOCATION` plus a foreground service with a
  persistent notification. The `geolocator` foreground notification config is
  set in `DeviceLocationSource`.
- **iOS**: `UIBackgroundModes: location` and
  `allowBackgroundLocationUpdates: true`. iOS may still suspend the app under
  memory pressure; the periodic session snapshot exists for that case.

### Maps

The route map has two renderers and picks between them automatically:

| Condition | Renderer |
|---|---|
| Online, ≥2 track points | `RouteMapView` — real raster tiles via `flutter_map` |
| Offline, tile fetch failed, or <2 points | `RouteMap` — coordinate-only custom painter |

**Tile sources** (all keyless, no API key required):

| Style | Provider | Notes |
|---|---|---|
| Dark | Esri World Dark Gray Canvas | Matches the app's near-black palette |
| Street | OpenStreetMap standard | Most detailed street data |
| Terrain | OpenTopoMap | Contour shading for hilly routes |

**Fallback is driven by real tile failures, not just a connectivity hint.**
A connected Wi-Fi network with no internet still degrades correctly: the first
failed tile flips the widget to the offline renderer and shows an
`OFFLINE MAP` badge. Tracking never depends on tiles.

The route is drawn as two polylines — a wide translucent glow pass under a
narrow solid core — with start/finish markers, and the overlay colour adapts
per basemap (lime on dark, deep green on light) so it stays legible.

Map style and the online/offline toggle live in Settings → Map.

### Tile caching and offline areas

Runners repeat the same routes, so tiles are cached and can be pre-downloaded.

**Cache** — `flutter_map_cache` + `dio_cache_interceptor` over a SQLite store
(`dio_cache_interceptor_db_store`). Policy is `forceCache` with a 30-day
staleness window, so a cached tile is always preferred over a blank one and a
failed fetch still serves the stale copy.

| Platform | Backend | Persistence |
|---|---|---|
| Android / iOS | SQLite via `sqflite` | Survives restarts |
| Web | In-memory store | Session only (see below) |

**Download this area** (Settings → Map) pre-fetches every tile within a 1.5 km
radius of your most recent run, across zoom 13–16. That is ~65 tiles for a
typical park loop. Progress is shown inline, and the tile count is capped at
1200 so a mis-set radius cannot download a continent.

Verified end-to-end: after downloading, opening an activity with all tile
hosts blocked produced **zero network requests** and a fully rendered street
map.

**Web caveat.** The SQLite store's web backend needs `sql.js` wired into
`index.html`, which is not bundled. Rather than fail every tile write, the web
build falls back to an in-memory store: tiles cache for the session and the
prefetch flow works, but they do not survive a reload. The Settings row says
"this session only" so the behaviour is never ambiguous. Native builds get full
persistence.

### Web

The web build exists for UI verification and uses Drift's WASM backend
(`web/sqlite3.wasm`, `web/drift_worker.js`). Location falls back to the
simulator because browsers do not expose background GPS.

---

## Implemented beyond the core spec

- **Voice announcements** — local TTS speaks milestones and loop completions.
  The engine is created lazily so a missing TTS engine never breaks recording.
- **Session recovery** — a snapshot is written every 10 s while recording. On
  next launch the home screen offers to save or discard the interrupted run,
  and saving recomputes splits and PRs from the recovered points.
- **Custom PR distances** — extra distances from settings are merged into the
  PR ladder without duplicating defaults.
- **GPX export** — full GPX 1.1 serialisation with round-trip parsing.

## Recording lifecycle

Two invariants the UI depends on:

1. **`start()` flips to recording before any `await`.** Acquiring a GPS fix can
   block on a permission dialog; the runner must see the timer running
   immediately regardless.
2. **Elapsed is wall-clock time, not the last GPS timestamp.** Deriving it from
   the track meant the timer froze until the first fix arrived — which looked
   like a hang on a real device.

Pausing freezes the clock and excludes the paused interval from both the live
display and the saved activity.

If location is unavailable (permission denied or services off) the start is
refused with the reason; see "Starting a run". There is no simulated
fallback.

## Android release manifest

`INTERNET` must be declared in `android/app/src/main/AndroidManifest.xml`.
Flutter's generated `debug` and `profile` manifests declare it for the tooling,
so a debug build has network access while a **release build silently does not**.
That made map tiles and the offline-area download fail only in release builds.

## Known limitations

- **Backup/restore** is not built. Data lives only in the app's database on
  this device.
- **Social features** are a later project: accounts, a feed, clubs and
  leaderboards.
- **Instagram sticker mode** needs a Facebook App ID (see Sharing).
- **Progress totals mix sports.** There is no per-sport filter on the
  Progress tab yet.
- **Web tile cache is session-only.** Persisting it needs `sql.js` in
  `index.html`; native platforms are unaffected.
- **Offline areas are square, not route-shaped.** A 1.5 km radius around the
  last run is downloaded; there is no "download along this GPX" option.
- **iOS background execution** is subject to OS suspension under memory
  pressure; the periodic snapshot is the mitigation.
