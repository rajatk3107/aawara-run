# Phase 7 — Photos on activities + keep screen on Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Attach photos to activities (add on Save/Edit, see on the activity, in the feed and in You › Photos) and keep the screen awake while recording.

**Architecture:** Schema v4 adds `activity_photos`; a `PhotoRepository` copies picked images into `<docs>/photos/<activityId>/` and stores relative paths. Screens read through photo providers. A `ScreenAwake` channel toggles `FLAG_KEEP_SCREEN_ON` from a listener in `AppShell`.

**Tech Stack:** Drift v4 migration + `drift_dev schema dump/generate`, image_picker (`pickMultiImage`, camera), Kotlin.

**Spec:** `docs/superpowers/specs/2026-11-27-round2-backup-photos-trophies-maps-sharing-design.md` (Phase 7).

## Global Constraints

- Photo rows store paths **relative** to the documents dir (`photos/<activityId>/<id>.jpg`), so backups restore anywhere.
- Picked images are capped at 2160 px on the long side, quality 88.
- Keep screen on defaults to **on**; setting key `keep_screen_on`.
- Share-screen photo choice is left to Phase 10 (the share screen is rebuilt there).

## Review Focus

- Deleting an activity must delete its photo files, not only the rows (cascade).
- Backing out of Save/Edit must not add or delete photos (changes apply on Save only).
- A photo row whose file is gone (manual deletion) must show a placeholder, not crash.
- A v3 backup restores into the v4 app (the backup copy migrates before rows are copied).
- Keep-awake must turn off when a recording is discarded or finished, not only when saved.

---

### Task 1: Schema v4 + `PhotoRepository`

**Files:** Modify `lib/data/database/tables.dart`, `app_database.dart` (v4, `ActivityPhotos`, index `idx_photos_activity`), regenerate `.g.dart`, `drift_schemas/drift_schema_v4.json`, `test/generated_migrations/`; Create `lib/data/repositories/photo_repository.dart`, `lib/domain/models/activity_photo.dart`; Modify `lib/application/records_service.dart` (`deleteActivity` also deletes the activity's photo folder via an optional `PhotoRepository`); Tests `test/integration/photo_repository_test.dart`, `test/integration/migration_test.dart` (v3→v4), `test/data/backup_service_test.dart` (v3 backup restores).

**Produces:**
- `class ActivityPhoto { String id; String activityId; String path /* absolute */; DateTime addedAt; }`
- `class PhotoWithActivity { ActivityPhoto photo; String activityName; DateTime startedAt; }`
- `PhotoRepository(AppDatabase db, {required Future<Directory> Function() docsDir})`: `Future<List<ActivityPhoto>> addPhotos(String activityId, List<String> sourcePaths)`, `Stream<List<ActivityPhoto>> watchFor(String activityId)`, `Future<List<ActivityPhoto>> photosFor(String activityId)`, `Stream<List<PhotoWithActivity>> watchAll()` (newest activity first, then sort order), `Future<void> delete(String photoId)`, `Future<void> deleteFilesFor(String activityId)`.
- Providers: `photoRepositoryProvider`, `activityPhotosProvider` (StreamProvider.family by activity id), `allPhotosProvider` (StreamProvider).

Tests: add copies files under `photos/<id>/` and returns absolute paths in order; delete removes row and file; deleteActivity (RecordsService) removes the folder; watchAll orders newest activity first; migration v3→v4 keeps activities and creates the table; a v3-schema backup restores.

### Task 2: Photos on Save / Edit

**Files:** Modify `lib/application/providers.dart` (`photoSourceProvider`: `Future<List<String>> Function(PhotoSource source)` with `enum PhotoSource { camera, gallery }`), `lib/presentation/screens/save_activity_screen.dart`; Create `lib/presentation/widgets/photo_strip.dart` (`PhotoThumb`, `showPhotoSourceSheet`); Test `test/widget/save_photos_test.dart`.

UI: "Photos" section after Description: thumbnails (key `photo-thumb-<i>`, remove × key `photo-remove-<i>`) and an add tile `add-photos` → sheet with `photo-camera` "Take photo" / `photo-gallery` "Choose from gallery". Pending adds and removals apply in `_save` after the activity id exists.

Tests: edit screen shows existing photos; adding two then Save stores two; removing one then Save deletes it; backing out changes nothing.

### Task 3: Photos on the activity, in the feed, and You › Photos

**Files:** Create `lib/presentation/screens/photo_viewer_screen.dart`, `lib/presentation/widgets/photo_grid.dart`; Modify `activity_detail_screen.dart` (strip `photo-strip` under the title block), `home_screen.dart` (`_MiniRoute` shows the first photo beside the route, key `feed-photo`), `you_screen.dart` (third segment `Photos` showing `PhotoGridSliver`); Test `test/widget/photos_ui_test.dart`.

`PhotoViewerScreen({required List<ActivityPhoto> photos, int initialIndex = 0, bool showOpenActivity = false})`: PageView + InteractiveViewer, title "2 of 5", delete (`photo-delete`, confirm), "Open activity" (`photo-open-activity`). Missing file → broken-image placeholder.

Tests: detail shows the strip and tapping opens the viewer at that photo; delete in the viewer removes it; You › Photos lists every photo newest first with an empty state "Photos you add to activities show up here."; a missing file shows the placeholder.

### Task 4: Keep screen on while recording

**Files:** Modify `MainActivity.kt` (`aawara/screen` `keepOn {on}`), `run_controller.dart` (`RunSettings.keepScreenOn = true`), `settings_repository.dart` (`keep_screen_on`), `providers.dart` (`screenAwakeProvider`, `setKeepScreenOn`), `settings_screen.dart` (switch `setting-keep-awake` in Recording), `app_shell.dart` (listener); Create `lib/data/device/screen_awake.dart`; Tests `test/widget/app_shell_test.dart`, `test/widget/settings_screen_test.dart`, `test/integration/settings_v2_test.dart`.

`class ScreenAwake { const ScreenAwake(); Future<void> set(bool on); }` (swallows `MissingPluginException`).

Tests: quick start → last call `true`; discard → `false`; setting off while recording → `false`; setting persists.
