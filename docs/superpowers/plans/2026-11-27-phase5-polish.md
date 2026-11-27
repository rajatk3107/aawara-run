# Phase 5 — Polish Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the app ready to hand over:
- search and filters on You → Activities;
- Settings regrouped, exposing the Phase 2 options and dropping dead placeholders;
- an updated README and a debug APK that builds.

**Architecture:**
- A pure `ActivityFilter` in the domain decides matches.
- `ActivityListSliver` takes a filter.
- `YouScreen` owns the filter state: a search field plus popup-menu chips.
- Settings keeps its row widgets and is regrouped.

**Tech Stack:** Flutter 3.44, Riverpod 2.6, Drift.

**Spec:** `docs/superpowers/specs/2026-11-26-strava-inspired-rebuild-design.md` (You §6: "Activities list with search and filters: sport, distance, date and tag"; "Settings, reorganised"; Phase 5).

## Global Constraints

- Offline, no accounts.
- Use our own wording, never Strava's.
- All existing tests stay green.
- `dart analyze lib test` is clean.

## Review Focus

1. **A filter that matches nothing.** Show "No activities match" with Clear filters, not the first-run empty state. → Task 1 test.
2. **A search with different case or extra spaces.** Matching is case-insensitive and trimmed. → Task 1 test.
3. **Changing a setting from its new place.** It persists. → Task 2 test.

---

### Task 1: Activity search and filters

**Files:**
- Create: `lib/domain/models/activity_filter.dart`
  - `DistanceBand { any, under5, from5to10, from10to21, over21 }`
  - `DateWindow { any, thisMonth, last3Months, thisYear }`
  - `ActivityFilter { query, sport, distance, date, tag }` with `matches(...)` and `isActive`
- Modify: `lib/presentation/widgets/activity_list.dart` (`ActivityListSliver({filter})` and the no-match state)
- Modify: `lib/presentation/screens/you_screen.dart`
  - Search field `Key('activity-search')`.
  - Chips `filter-sport`, `filter-distance`, `filter-date` and `filter-tag`, each a popup menu.
  - The sport menu lists only the sports you have.
- Test: `test/domain/activity_filter_test.dart`, add to `test/widget/you_screen_test.dart`

- [ ] **Step 1:** Write the failing tests.
  - The query matches the name or description, case-insensitively and trimmed.
  - Each band and window has correct boundaries: 5 km is in `from5to10`, and this month starts on the 1st at 00:00.
  - Filtering by tag and by sport works.
  - Widget: typing "tempo" leaves one row.
  - The Ride chip leaves the ride.
  - A query with no match shows "No activities match", and Clear filters restores every row.
- [ ] **Steps 2–5:** run, implement, run green, then commit `phase5: activity search and filters`.

### Task 2: Settings regrouped

**Sections, in order:**
1. **Units.**
2. **Recording:** auto-pause for runs, auto-pause for rides, automatic loop detection, loop radius.
3. **Voice and alerts:**
   - voice announcements;
   - cue distance (0.5 / 1 / 2 km, segmented);
   - announce pause and resume;
   - milestone banners.
4. **Map.**
5. **Records:** rebuild records.
6. **About.**

The "GPX export" and "Backup" placeholder rows are removed. GPX now lives on each activity's Share screen, and backup is not built.

- [ ] **Step 1:** Write the failing tests.
  - The section headers appear in this order.
  - Toggling "Auto-pause for runs" persists.
  - Picking the 2 km cue persists 2000.
  - There is no "Backup" row.
- [ ] **Steps 2–5:** run, implement, run green, then commit `phase5: settings regrouped`.

### Task 3: README and build

- [ ] Update `README.md` with:
  - the five tabs;
  - recording (sports, auto-pause, cues, save and edit, manual entries, crop);
  - records and Progress;
  - sharing (templates, privacy trimming, Instagram notes including the Facebook App ID, gallery);
  - the test command.
- [ ] Run `flutter build apk --debug`. Expected: built.
- [ ] Commit `docs: README for the rebuilt app`.
