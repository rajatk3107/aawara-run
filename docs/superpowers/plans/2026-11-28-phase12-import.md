# Phase 12 — Import history Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Bring a whole Strava archive, or any single GPX/FIT/TCX file, into the app as normal activities. Records, trophies, heatmap and statistics then cover the full history.

**Architecture:** Pure readers turn each format into an `ImportedActivity` (raw `GpsPoint`s, heart rate, summary hints). A `StravaArchive` reads the zip's `activities.csv` and finds each file. An `ImportService` builds tracks with the existing `TrackBuilder` + `SplitsEngine` and saves through `ActivityRepository.saveCompleted`, skipping duplicates. It parses in a background isolate, in batches, and can be cancelled. Records are rebuilt once at the end.

**Tech Stack:** Dart, `xml`, `archive` (zip + gzip), Drift schema v5.

**Spec:** `docs/superpowers/specs/2026-11-28-round3-roadmap.md` (Phase 12).

## Global Constraints

- Branch `round-3`, local commits only.
- External id format: `strava:<Activity ID>` for archive rows, `file:<sha1 of bytes>` for single files.
- Duplicate rule: same external id, or the same sport family starting within 2 minutes of an existing activity.
- FIT epoch: 1989-12-31T00:00:00Z (Unix 631065600). Semicircles → degrees: × 180 / 2^31.
- Unknown sport → `SportType.workout`. Activities with fewer than 2 GPS points become manual activities, keeping the CSV/file distance and time.
- Heart rate is parsed and kept on `ImportedActivity` now. It is stored in Phase 17.

## Review Focus

- A corrupt or unsupported file is skipped and counted as "couldn't read"; the rest still imports.
- Re-importing the same archive adds nothing.
- Watch FIT files with developer fields, big-endian definitions, compressed timestamps and unknown messages decode without throwing.
- CSV descriptions with commas, quotes and newlines parse correctly.
- Cancel mid-import keeps what was already imported (each batch commits) and still rebuilds records.

---

### Task 1: Schema v5 + `ImportedActivity` + GPX/TCX readers

**Files:**
- Modify `tables.dart` (`source` default 'recorded', `externalId` nullable) and `app_database.dart` (v5 migration + index `idx_activities_external`).
- Regenerate code and snapshots.
- Create `lib/data/import/imported_activity.dart`, `gpx_reader.dart`, `tcx_reader.dart`.
- Tests: `test/data/import/gpx_reader_test.dart`, `tcx_reader_test.dart`, `test/integration/migration_test.dart` (v4→v5).

**Produces:**
- `class ImportedActivity { String? name; SportType? sport; DateTime? startedAt; List<GpsPoint> points; List<int?> heartRate; double? distanceMeters; Duration? elapsed; Duration? moving; int? calories; String? description; }`
- `ImportedActivity readGpx(String xml)`
- `ImportedActivity readTcx(String xml)`
- `class ImportFormatException implements Exception`

### Task 2: FIT decoder

**Files:** Create `lib/data/import/fit_reader.dart`, `test/support/fit_writer.dart` (test-only encoder), `test/data/import/fit_reader_test.dart`.

**Produces:** `ImportedActivity readFit(Uint8List bytes)` — reads file_id, record (timestamp, position, altitude, enhanced_altitude, heart_rate, distance), session (sport, sub_sport, start_time, total_elapsed_time, total_timer_time, total_distance, total_calories).

**Tests:**
- Positions and times.
- Compressed timestamp headers.
- Big-endian definitions.
- Developer fields skipped.
- Unknown messages skipped.
- Invalid values (0x7FFFFFFF positions, 0xFF heart rate) dropped.
- Session sport mapping (running+trail → trail run, cycling → ride).
- A truncated file returns what was read before the cut.
- A non-FIT file throws `ImportFormatException`.

### Task 3: Strava archive reader

**Files:** Create `lib/data/import/csv.dart`, `lib/data/import/strava_archive.dart`, `lib/data/import/sport_names.dart`; Tests `test/data/import/csv_test.dart`, `strava_archive_test.dart`.

**Produces:**
- `List<List<String>> parseCsv(String text)`
- `SportType? sportFromName(String name)` — Strava, GPX `<type>` and TCX names.
- `class ArchiveEntry { String externalId; String name; SportType sport; DateTime? date; String? description; String? filePath; double? distanceMeters; Duration? elapsed; Duration? moving; int? calories; List<String> media; }`
- `class StravaArchive { static StravaArchive open(String zipPath); List<ArchiveEntry> entries; Uint8List? read(String path); void close(); }`

**Tests:**
- Quoted fields with commas, quotes and newlines.
- Duplicate header names (the metre-valued `Distance` is used).
- Date parsing.
- The file and media columns.
- Sport mapping.
- A zip without `activities.csv` → `ImportFormatException`.

### Task 4: `ImportService`

**Files:** Create `lib/application/import_service.dart`; Modify `activity_repository.dart` (`saveCompleted` gains `source`, `externalId`; `existingStarts()`; `hasExternalId`); `providers.dart` (`importServiceProvider`); Test `test/integration/import_service_test.dart`.

**Produces:**
- `class ImportPreview { int total; int duplicates; int withoutGps; DateTime? first; DateTime? last; Map<SportType,int> bySport; }`
- `class ImportResult { int imported; int skipped; int failed; bool cancelled; }`
- `ImportService({activities, photos, records, settings})`:
  - `Future<ImportPreview> previewArchive(StravaArchive)`
  - `Future<ImportResult> importArchive(StravaArchive, {onProgress, isCancelled})`
  - `Future<ImportResult> importFile(String path)` — format sniffed from the extension and content.

**Tests:**
- An archive with a GPX, a FIT.gz, a TCX.gz and a manual row imports 4, with distances and splits.
- Photos are attached.
- Re-import adds 0.
- An existing recorded run 1 minute apart is skipped.
- A corrupt file counts as failed and the others import.
- Cancel after the first batch keeps it.
- Records are rebuilt (a PR appears).
- A single GPX file imports with `file:` id.

### Task 5: Settings › Import + "Open with"

**Files:**
- Create `lib/presentation/widgets/import_flow.dart`.
- Modify `settings_screen.dart` (section "Import": `import-archive`, `import-file`), `MainActivity.kt` + `AndroidManifest.xml` (VIEW/SEND intent filters for gpx/fit/tcx, `aawara/incoming` channel), `app_shell.dart` (handle an incoming file).
- Test `test/widget/import_flow_test.dart`.

**Flow:**
1. Pick → preview dialog: "1,240 activities · 2019–2026 · 38 already here · 12 without GPS".
2. `import-confirm` → progress "312 of 1,240" with Cancel.
3. Summary snackbar: "Imported 1,190 · 38 already here · 12 couldn't be read".
4. Records rebuild (`withRebuildProgress`).

**Tests:** preview text; confirm imports (fake service); cancel; single file imports and opens the activity; refused while recording.
