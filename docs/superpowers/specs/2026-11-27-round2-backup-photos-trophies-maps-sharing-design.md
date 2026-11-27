# Aawara Run — round 2: backup, photos, trophies, real maps, share grid — design

**Status:** requested by Rajat on 2026-11-27 after the on-device check of phases 1–5. He has asked before to skip questions and to finish everything on one branch before reporting, so every call below not quoted from him is mine.
**Branch:** `phase-2-tracker` (local commits only, never pushed).
**Base spec:** `docs/superpowers/specs/2026-11-26-strava-inspired-rebuild-design.md` — its rules still hold: offline, no accounts, our own look (dark + lime, Barlow Condensed + Inter), never Strava's names or wordmark.

## What Rajat asked for (his words, condensed)

1. "Backup and restore first, then photos on activities and keep-screen-on, then trophies and statistics. All of it works offline."
2. "Add more sharing screens."
3. "The map I see after completion is just a black background thing and not the actual map."
4. "Add a share screen with running animation … shows running path along with avg pace and distance at that time."
5. "Give a play option on map."
6. "In share screen for map card, there is just dark bg … add a real map behind" and "a few more screens".
7. "Remove the bottom bar when in share mode, it takes up screen space."
8. "Add the share screen like Strava in a grid, instead of selecting one at a time."

## Order (my call, following his priority)

Phase 6 backup & restore → Phase 7 photos + keep screen on → Phase 8 trophies + statistics → Phase 9 real maps + in-app replay → Phase 10 share grid, more templates, real-map cards, replay video. Photos come before the share grid so activity photos can be card backgrounds; backup is written so later file types (photos) slot in.

## Phase 6 — Backup & restore

- **One file:** `aawara-run-backup-YYYY-MM-DD.zip` holding `manifest.json`, `aawara_run.sqlite` (a consistent copy made with `VACUUM INTO`), and `files/<path relative to the app documents dir>` for the profile photo (and activity photos from phase 7).
- **Manifest:** `format: "aawara-run-backup"`, `version: 1`, `schemaVersion`, `createdAt`, `activityCount`, `files` (relative paths).
- **Where it goes:** Android's "Save as" picker (Storage Access Framework), so Downloads, Google Drive or any provider works with no account in the app. Restore uses the matching "Open" picker. A small `aawara/files` channel in `MainActivity` does both and streams the copy.
- **Restore replaces everything on the phone** after a confirm dialog that shows the backup's date and activity count. It is refused while a recording is in progress or saved-but-unfinished session exists.
- **How restore works:** the backup DB is copied to a temp file and opened once with `AppDatabase` so Drift migrates it to the current schema; then the live DB `ATTACH`es it and, inside one transaction with foreign keys off, empties every table and copies rows back by **column name** (columns present in both). Files are extracted into the documents dir and the stored profile-photo path is rewritten to the current location. Then the app reloads its data providers and records are re-checked (`ensureConsistent`).
- A backup newer than this app's schema, or a file that is not our backup, is rejected with a plain message and nothing changes.
- **Settings › Backup:** "Back up now", "Restore from backup", and "Last backup: <date>" / "Never backed up".

## Phase 7 — Photos on activities + keep screen on

- **Schema v4:** `activity_photos` (id, activity_id → activities ON DELETE CASCADE, path relative to the documents dir, added_at, sort_order).
- Photos are copied into `photos/<activityId>/<id>.jpg` (picker resizes to 2160 px). Deleting a photo or its activity deletes the file.
- **Where photos appear:**
  - Save/Edit screen: a "Photos" row with thumbnails, add (camera or gallery, several at once) and remove.
  - Activity detail: a photo strip; tap for a full-screen swipeable viewer with pinch-zoom and delete.
  - Home feed card: the first photo sits beside the route thumbnail.
  - You › Photos: every photo, newest first; tapping opens the viewer with "Open activity".
  - Share: activity photos are offered first as card backgrounds.
  - Backup includes `photos/`.
- **Keep screen on:** Settings › Recording › "Keep screen on while recording", default **on**. While a recording is live or paused the window keeps the screen awake (an `aawara/screen` channel setting `FLAG_KEEP_SCREEN_ON`); it is released when the recording ends or the setting is turned off.

## Phase 8 — Trophies & statistics

- **Statistics (You › Statistics):** per sport (chips only for sports you have):
  - Last 4 weeks: activities per week, distance per week, time per week.
  - This year: activities, distance, time, elevation gain.
  - All time: activities, distance, time, elevation gain, longest activity, biggest climb, best week, best month, longest daily streak.
- **Trophies (You › Trophies), earned from your own history, offline:**
  - Firsts: first activity, first 5K, 10K, half marathon, marathon (single run-family activity at or over the distance).
  - Lifetime distance: 50, 100, 250, 500, 1,000 km.
  - Activity count: 10, 50, 100.
  - Streaks: 3, 7, 30 days in a row; 4 and 12 weeks in a row.
  - Time of day: early bird (start before 6:00), night owl (start at or after 21:00).
  - Monthly badges, earned again each month: 50 km in a month, 100 km in a month, 10 activities in a month, 500 m climbed in a month.
  - Each trophy shows the date earned or progress toward it. Earned dates come from the activity that crossed the line.
  - The run summary lists trophies the new activity earned.
- A pure engine computes both, with unit tests; no new tables.

## Phase 9 — Real maps & in-app replay

- **Why the map looked black:** route maps after a run and on the activity page ignored the Map style setting and always used Esri's dark grey base, which has no labels and is nearly black.
- **Fix:**
  - Every route map follows the setting.
  - Dark gets Esri's dark grey **labels** overlay.
  - Two new styles: **Light** (Esri light grey base + labels) and **Satellite** (Esri World Imagery + labels).
  - A layers button on the activity map switches style (and saves it).
  - Stored values `dark`, `light` (Street/OSM) and `terrain` keep their meaning.
- **Replay on the activity map (play button):**
  - The route draws itself with a moving marker over ~12 s.
  - A small panel shows distance, moving time and average pace at that moment.
  - Controls: play/pause, a scrubber, and 1×/2× speed.
  - Pauses in the recording are skipped (moving time drives it).

## Phase 10 — Share grid, more designs, real-map cards, replay video

- **Grid:**
  - Share opens a 2-column grid of every design that fits the activity, each a live preview; tap selects it (outline + check).
  - The template chip bar and the options row are gone (this is the "bottom bar" he wants removed).
  - Only a slim action row stays: Story · WhatsApp · Save · Copy · More (plus GPX when there is a track).
  - Background (Clear / Dark / Photo) and the name toggle move to app-bar buttons.
  - Tapping the selected tile again opens the big preview, where a photo background can be dragged and pinched as today.
- **New sticker designs:** dotted list, big stack, stats over route, sideways stats, route + wordmark, elevation profile. **New full-frame designs:** full-bleed map with stats, map story.
- **Real map on map cards:** route bounds → tiles at a fitting zoom from the Light style (Dark when the dark background is chosen), drawn into one image with the route on top and the tile credit printed small. Tiles go through the existing tile cache. With no network it falls back to today's drawn background.
- **Copy:** copies the PNG to the clipboard (FileProvider URI, `aawara/share` `copyImage`).
- **Replay video ("Replay" tile):**
  - The same animation as the in-app replay, on the real map, with distance and average pace at that moment.
  - 720×1280, 30 fps, about 8 s plus a 1.5 s hold on the finish.
  - Frames are painted with `dart:ui` and encoded to H.264 MP4 by Android `MediaCodec` + `MediaMuxer` (`aawara/video` channel), with a progress dialog and cancel.
  - Shares as video to Story, WhatsApp, Save (Movies) or More; Copy is disabled for video.

## Non-goals this round

GPX import, Health Connect, bike gear, sensors, social, routes, lock-screen controls, 3D flyover, cloud sync with accounts.

## Anti-goals

- Restore must never leave a half-restored database: it is all-or-nothing.
- No feature may need an account or a server we run.
- No Strava names, logo or wording on cards or screens.
