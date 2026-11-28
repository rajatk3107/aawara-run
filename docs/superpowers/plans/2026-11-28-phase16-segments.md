# Phase 16 — Personal segments Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Mark a stretch of any run as a segment. Every run that covers it, past or future, is timed, with your own leaderboard and a best-time badge.

**Architecture:**
- A pure `SegmentMatcher` finds passes of a segment polyline in a track.
- Schema v7 stores segments and their efforts.
- A `SegmentRepository` creates segments from an activity's points, matches one activity against every segment (on save, import and crop) or one segment against every activity (on create), and answers leaderboard queries.
- Screens: create from the activity page, the activity's segments section, a segment leaderboard, and a Progress card.

**Tech Stack:** Dart, Drift v7, Riverpod.

**Spec:** `docs/superpowers/specs/2026-11-28-round3-roadmap.md` (Phase 16).

## Global Constraints

- **Matching:**
  - A pass starts at the track point closest to the segment start among points within 25 m of it.
  - Every point until the end must stay within 30 m of the segment polyline.
  - It ends at the closest point within 25 m of the segment end.
  - The distance covered must be within ±10% of the segment's length.
  - Time is elapsed (timestamps), so stopping in a segment counts.
  - Reverse direction doesn't count; two passes in one run both count.
- **Segment polyline:** the chosen stretch of the source activity, thinned to a point every ≥ 10 m. The minimum length is 100 m.
- **Run-family sports only**, the same as records.
- **Schema v7:**
  - `segments` (id, name, distance_meters, points_json, created_at).
  - `segment_efforts` (id, segment_id → segments ON DELETE CASCADE, activity_id → activities ON DELETE CASCADE, start_time, elapsed_ms, start_meters, end_meters).

## Review Focus

- Deleting an activity removes its efforts; deleting a segment removes its efforts.
- Re-matching an activity (crop, re-import) replaces its efforts instead of adding duplicates.
- A run that clips the start and leaves early is not a pass.
- A loop segment whose start and end are close together still matches once per lap, not at every point.
- A backup restore carries segments (the tables are copied generically).

---

### Task 1: `SegmentMatcher`

**Files:** Create `lib/domain/engines/segment_matcher.dart`; Test `test/engines/segment_matcher_test.dart`.

**Produces:**
- `class SegmentPass { int startIndex; int endIndex; Duration elapsed; double meters; DateTime start; }`
- `SegmentMatcher.match(List<RoutePoint> segment, double segmentMeters, List<TrackPoint> track) → List<SegmentPass>`
- `SegmentMatcher.thin(List<TrackPoint>, {double every = 10}) → List<RoutePoint>`

**Tests:** a straight pass matches with the right time; reverse doesn't; leaving the line midway doesn't; too short or too long doesn't; two passes count twice; a pause in the middle counts toward time; a loop segment matches once per lap.

### Task 2: Schema v7 + `SegmentRepository` + hooks

**Files:**
- Modify `tables.dart`/`app_database.dart` (v7); create `lib/data/repositories/segment_repository.dart`, `lib/domain/models/segment.dart`.
- Hook `matchActivity` into `RunController.finish`, `ImportService._save` and the crop screen.
- Providers.
- Tests: `test/integration/segment_repository_test.dart`, `migration_test.dart`.

**Produces:**
- `class Segment { String id; String name; double meters; List<RoutePoint> points; DateTime createdAt; }`
- `class SegmentEffortRow { int id; String segmentId; String activityId; String activityName; DateTime start; Duration elapsed; int rank; }`
- `SegmentRepository`:
  - `create(name, activityId, startIndex, endIndex) → Segment`
  - `matchAll(Segment, {onProgress}) → int`
  - `matchActivity(String activityId)`
  - `all()`, `byId`, `efforts(segmentId)` (ranked), `effortsFor(activityId)` (with rank and isBest), `delete(segmentId)`, `rename`

**Tests:** create thins and measures; matchAll finds passes in existing runs (not rides); matchActivity replaces old efforts; ranks; deleting the activity or segment cascades; v6→v7 migration.

### Task 3: Screens

**Files:** Create `lib/presentation/screens/create_segment_screen.dart`, `segment_screen.dart`, `lib/presentation/widgets/segments_section.dart`; Modify `activity_detail_screen.dart` (header button `segment-create`, section `activity-segments`), `progress_screen.dart` (`segments-card`); Test `test/widget/segments_ui_test.dart`.

**Tests:** create a segment from an activity (adjust start/end, name, save) → the effort count message; the activity page lists its segment efforts with rank; the segment screen shows the leaderboard and deletes; the Progress card lists segments with best times.
