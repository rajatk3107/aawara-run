# Phase 20 — Merge activities Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Combine 2 or more activities into one, by hand, so duplicates (the same run from Strava, a watch and the phone) and split recordings (stopped and restarted) show as a single activity with the details of all of them.

**Architecture:**
- **Engine:** a pure `ActivityMerger` takes each activity's annotated track, heart rate and details. It groups activities whose times overlap (duplicates), keeps the best track per group, fills heart rate from the others by time, and joins the groups in time order (pieces).
- **Repository:** `ActivityRepository.merge(primaryId, otherIds)` writes the result into the primary activity in one transaction. It replaces points, splits, laps and the summary, moves photos, merges details and deletes the others.
- **Service:** `MergeService` then rebuilds records and re-matches segments.
- **UI:** a "Merge with…" item in the activity page's ⋯ menu opens a picker of nearby activities and asks for confirmation.

**Tech Stack:** Dart, Drift, Riverpod.

**Spec:** Rajat's request (2026-11-28): "combine 2-3 activities in single one, so that duplicate entries do not show up … manually … It should combine details from all activities." The calls below are mine, made under his standing "use the defaults".

## Global Constraints

- **Overlap:** two activities are duplicates when their time ranges overlap by at least half of the shorter one, or they start within 2 minutes (the import's rule).
- **Per duplicate group:** the base track is the one with the most GPS points; ties go to the primary.
  - Heart rate per base point comes from the base, else from the others' points nearest in time (within 10 s, `alignHeartRate`).
  - Calories are the highest in the group.
- **Pieces** (groups in time order) are joined:
  - each piece's cumulative metres and moving time continue from the previous piece's end;
  - no distance is credited for the gap between pieces;
  - elapsed time runs from the first start to the last end;
  - calories are summed.
- **Without any GPS track** (all manual):
  - duplicates keep the longest entry's distance and time;
  - pieces sum distance and moving time;
  - the start is the earliest and the end the latest.
- **Manual entries mixed with GPS ones:** manual entries add details only.
- **Details:**
  - name, sport, hide distances: from the primary;
  - description and private notes: the primary's, then each other's distinct non-empty text, joined by blank lines;
  - tag, perceived effort, gear: the primary's, else the first other's that has one;
  - all photos are moved to the primary, after its own;
  - weather: the primary's, else the first other's.
- **Laps:** each base track's laps are carried over with its piece's metre and moving offsets. Loops are dropped for joined pieces, and milestones are cleared (as crop does).
- **After writing:** `RecordsService.rebuildAll()`, `SegmentRepository.matchActivity(primaryId)`, and invalidate activity providers.
- **Picker candidates:** activities starting from 1 day before to 1 day after the primary, closest start first, excluding the primary.
- **Confirmation:** "Merge N activities into one? The other N−1 are removed. This can't be undone."

## Review Focus

- Merging a run with its own Strava copy leaves one activity with the phone's GPS and heart rate and the Strava photos and description.
- Two halves of a run join into one with the right distance and moving time. The gap is neither distance nor moving time.
- Records after a merge equal a full rebuild (no stale best efforts for deleted activities).
- A later re-import of the Strava archive treats merged-away activities as duplicates (time overlap) and doesn't bring them back.
- Merging is refused with fewer than 2 activities, and never touches activities outside the selection.

---

### Task 1: `ActivityMerger` engine

**Files:** Create `lib/domain/engines/activity_merger.dart`; Test `test/engines/activity_merger_test.dart`.

**Produces:**
- `class MergeInput { String id; SportType sport; DateTime start; DateTime end; List<TrackPoint> track; List<int?> heartRates; double distanceMeters; Duration moving; int calories; List<Lap> laps; }`
- `class MergeOutput { List<TrackPoint> track; List<int?> heartRates; List<Lap> laps; DateTime start; DateTime end; double distanceMeters; Duration moving; int calories; bool joined; }`
- `ActivityMerger.merge(MergeInput primary, List<MergeInput> others) → MergeOutput`
- `ActivityMerger.overlaps(a, b) → bool`

**Tests:**
- two duplicates: the longer track wins and heart rate fills from the other;
- two pieces join, with continuous distance and moving time, a gap that counts for neither, and elapsed time spanning both;
- three activities (two duplicates plus a later piece);
- all manual, as duplicates and as pieces;
- manual plus GPS: the GPS defines it;
- laps are offset;
- calories follow the max/sum rules.

### Task 2: `ActivityRepository.merge` and `MergeService`

**Files:**
- Modify `lib/data/repositories/activity_repository.dart` (`merge`, `mergeCandidates(id)`), `photo_repository.dart` (`moveAll(from, to)`).
- Create `lib/application/merge_service.dart` and add `mergeServiceProvider`.
- Test: `test/integration/merge_activities_test.dart`.

**Tests:**
- a phone run with heart rate and its Strava copy (photo, description) merge into one row with the phone's points, heart rate, the description and the photo;
- the other row is gone, and its photos and best efforts are gone or moved;
- two halves join, and records equal a rebuild;
- details are combined;
- candidates are within ±1 day, nearest first;
- fewer than 2 activities throws;
- a re-import of an archive holding the merged-away run skips it.

### Task 3: Merge UI

**Files:** Create `lib/presentation/screens/merge_screen.dart`; Modify `activity_detail_screen.dart` (⋯ menu item `activity-merge`); Test `test/widget/merge_ui_test.dart`.

**UI keys:**
- `activity-merge`;
- candidate tiles `merge-pick-<id>` (checkboxes);
- `merge-go` (disabled until one is picked);
- the confirm dialog `merge-confirm`;
- after merging, the primary's page shows the combined activity and a snackbar "Merged N activities".

**Tests:**
- the menu opens the picker with nearby activities;
- picking and confirming merges and shows the snackbar;
- cancel changes nothing;
- with no nearby activities it says so.
