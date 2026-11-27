# Aawara Run — Strava-inspired rebuild (Project 1) — design

**Status:** agreed in conversation on 2026-11-26. Rajat opted to skip further questions and asked to start building.
**Reference material:** `research/strava/STRAVA_FEATURES.md` (feature teardown, 14 sections), `research/strava/notes-raw.md`, and 417 screenshots in `research/strava/screenshots/` (cited as [NNN]).

## Intent

Aawara Run is an offline-first GPS running tracker (Flutter, Riverpod, Drift). Rajat wants it to feel like Strava in structure and depth. The priorities are the **activity tracker**, **records**, and **sharing**. It must keep Aawara Run's own identity: the dark and lime palette, Barlow Condensed and Inter.

## Decisions made by Rajat

- **Offline, with no accounts, for this project.** Social features (accounts, server, feed, kudos, comments, clubs, challenges, leaderboards, messages) are a **later project**.
- **App structure is option A, five tabs:** **Home · Maps · Record · Progress · You**.
  - **Home:** week snapshot, streak, goal, and your recent runs.
  - **Maps:** a heatmap of every run you've done. Routes come in project 2.
  - **Record:** a big centre button that opens the tracker.
  - **Progress:** records, best efforts, training log, charts, and the monthly recap.
  - **You:** profile, all activities with search, shoes, and settings.
- **"You are free to rewrite everything."** The play-back that profile name and photo appear on share cards, with an option to hide them, was accepted ("everything is fine").

## Decisions left to the builder (my calls)

- Keep the tested pure-Dart engines in `lib/domain/engines/`: GPS filter, track builder, splits, PRs, loops and milestones (185 tests). Rewrite everything around them: schema additions, recording flow, screens and navigation.
- **Inspired by, not copied from, Strava.** Do not use Strava's names, wordmark or proprietary terms. Use our own wording:
  - "Kudos" is not used.
  - "KOM/QOM/CR" becomes **best efforts**.
  - "Athlete Intelligence" becomes **run notes**.
  - "Flyover" becomes **route replay**.
  - "Beacon" becomes **live share** (out of scope anyway).
- Android first; testing happens on Rajat's Galaxy S23 Ultra. iOS must still compile.
- There is no git repository. A snapshot of the pre-rewrite code is at `.backup/pre-rewrite-2026-11-26.tar.gz`. Each task ends with the full test suite green instead of a commit.

## Goals by area

### Tracker (teardown §2)
- **Sport types** with GPS (Run, Trail Run, Walk, Hike, Ride, Wheelchair) plus manual-only types. PRs and pace apply to the run family; ride shows speed.
- **Record screen:**
  - Pre-start: sport, GPS state, loop mode, audio cues.
  - Live: switch between map and big numbers.
  - One big Pause button; when paused, show "Stopped" with **Resume / Finish**.
- **Auto-pause:**
  - Run: no movement for ~3 s.
  - Ride: below ~1 m/s.
- **Audio cues:**
  - Distance cue: off, every 1 km, or every 0.5 km.
  - Start, pause, resume and finish announcements.
- **Save screen**, which is also the Edit screen:
  - Auto title.
  - Description, sport, tag, perceived effort (1–10), private notes, shoe.
  - Hide start/end distance for sharing.
  - Discard with a confirm step.
  - **Back from Save resumes the recording.**
- **Manual activity:** date, start time, duration, distance, and pace calculated automatically.
- **Crop:** trim start and end.

### Records and Progress (§3.3, §5)
- **Wider PR ladder:** 400 m, ½ mi, 1K, 1 mi, 2 mi, 5K, 10K, 15K, 10 mi, 20K, Half Marathon, 30K, Marathon, plus custom distances.
- **Best Efforts screen for each distance:**
  - Analysis: all-time top 3 with medals, a progression chart, filter by year, and a list by year with ranks.
  - Top 10.
  - Empty state with a "Record now" button.
- **Results on the activity:** ranks with ▼/▲ delta against the previous best, plus "same route" comparisons (matched runs).
- **Progress tab:**
  - This week, plus a 12-week chart.
  - Metric chips (distance, time, elevation, runs) and ranges (1M, 3M, 6M, YTD, 1Y), with compare-to-previous-period.
  - Streak in weeks, with a calendar.
  - Training log (week rows with day bubbles sized by duration).
  - Goals: weekly, monthly or yearly × distance, time or runs.
  - Monthly recap story.

### Sharing (§4)
- **Share cards** rendered on the phone at **1080×1920**, mostly with **transparent** backgrounds. Original designs:
  - Stats line
  - Stats grid
  - Route + stats
  - Route only
  - PR medal
  - Splits bars
  - Ticket card
  - Stat chips
  - Map card (opaque)
  - Story card with a "link sticker" area
- **Photo background:** pick a photo, then position and scale the sticker on top.
- **Targets:**
  - Instagram Stories, direct on Android, with fallback to the share sheet.
  - WhatsApp and the system share sheet.
  - Save to gallery.
  - GPX file.
- **Monthly recap share** with toggles for profile photo and comparison.
- **Share a PR** from Best Efforts.
- Start and end of the route are trimmed according to the activity's hide-distance setting.

### Maps (§8, reduced)
- A heatmap of every recorded track on the existing tile stack, working offline with cached tiles. Tapping a track opens the activity.

### You (§6, reduced)
- Profile: name, photo and weight; weight is used for calories.
- Activities list with search and filters: sport, distance, date and tag.
- Shoes: mileage, alert distance (default 700 km), retire.
- Settings, reorganised.

## Non-goals (this project)
- Accounts, server, sync, feed, kudos, comments, clubs, challenges, segments, leaderboards, messages.
- Route builder and saved routes (project 2).
- BLE sensors, watch import, AI summaries, subscriptions, 3D flyover video.

## Anti-goals (would make this a failure even if it "works")
- Losing a run: a crash, back press or discard without confirming must never drop a recording.
- Showing invented data. Real runs never fall back to simulated GPS (an existing rule in README "Starting a run").
- Share images that reveal home location despite the hide-start/end setting.
- Looking or reading like a Strava clone, through its names, wordmark or orange branding.
- Regressing the tested engines. All of the existing 185 tests must stay green.

## Phases (one plan each, each ships working software)
1. **Foundation and shell:** schema v3 (sport, details, gear), domain sport types, gear and profile repositories, five-tab shell, Maps heatmap, You tab with profile and shoes.
2. **Tracker:** record screen redesign, auto-pause, audio cue options, Save/Edit screen, discard flow, manual activity. (Crop moved to Phase 3, because it needs the records rebuild.)
3. **Records and Progress:** records rebuild and crop, PR ladder, Best Efforts screen, results deltas, matched runs, Progress tab (charts, streaks, training log, goals), Home cards.
4. **Sharing:** card renderer and templates, photo background composer, share targets (Instagram Stories intent, gallery, share sheet), monthly recap story and share, PR share.
5. **Polish:** activity search and filters, settings reorganisation, README update, end-to-end check on device.
