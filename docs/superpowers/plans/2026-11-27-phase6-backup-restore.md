# Phase 6 — Backup & restore Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** One-file backup of everything (DB + photos) saved anywhere through Android's picker, and an all-or-nothing restore.

**Architecture:** A pure-Dart `BackupService` (Drift + `archive`) writes and reads the zip; a tiny `aawara/files` channel opens Android's Save-as / Open pickers and streams the copy; Settings drives the flow and reloads data by invalidating repository providers.

**Tech Stack:** Flutter 3.44, Drift (sqlite3), `archive ^4.0.9` (in the pub cache), Kotlin `MainActivity`.

**Spec:** `docs/superpowers/specs/2026-11-27-round2-backup-photos-trophies-maps-sharing-design.md` (Phase 6).

## Global Constraints

- Offline; no accounts. Local commits only on `phase-2-tracker`.
- File name `aawara-run-backup-YYYY-MM-DD.zip`; manifest `format: "aawara-run-backup"`, `version: 1`.
- Restore is all-or-nothing and refused while a recording is live or an `active_session` row exists.
- Backed-up directories under the documents dir: `profile/`, `photos/`.

## Review Focus

- A backup taken mid-recording must not resurrect the session on restore → the snapshot drops `active_session`.
- A backup from an older schema (v3 file into v4 app later) must restore → the backup DB is opened by `AppDatabase` (migrates) before copying, and copying is by column name.
- A non-zip, a zip without our manifest, or `schemaVersion` above the app's → `BackupFormatException`, live data untouched.
- The profile photo path from another install (different documents dir) must point to the restored file.
- Failure halfway through the row copy must roll back (one transaction).

---

### Task 1: `BackupService`

**Files:** Create `lib/data/backup/backup_service.dart`; Test `test/data/backup_service_test.dart`; Modify `pubspec.yaml` (`archive: ^4.0.9`).

**Produces:**
- `class BackupInfo { DateTime createdAt; int schemaVersion; int activityCount; List<String> files; }`
- `class BackupFormatException implements Exception { String message; }`
- `class BackupService({required AppDatabase db, required Future<Directory> Function() docsDir, required Future<Directory> Function() tempDir, DateTime Function() clock = DateTime.now})`
  - `static String fileNameFor(DateTime d)`
  - `Future<File> create()` — zip in `<temp>/backup/`
  - `Future<BackupInfo> inspect(File zip)`
  - `Future<BackupInfo> restore(File zip)`
  - `Future<DateTime?> lastBackupAt()` / `Future<void> markBackedUp(DateTime at)` (user_settings key `backup.last`)

Tests (file-backed temp DBs via `NativeDatabase(File)`; `VACUUM INTO` needs a file or memory source — both fine):
- `create then restore into an empty database brings back activities, points, records, settings and the profile photo`
- `restore replaces what was there` (live DB has a different activity → gone after restore)
- `the snapshot leaves out an in-progress session`
- `a file that is not a backup is rejected and nothing changes`
- `a backup from a newer schema is rejected`
- `the profile photo path is moved to this install's documents dir`
- `fileNameFor` → `aawara-run-backup-2026-11-27.zip`

### Task 2: `aawara/files` channel + `DocumentPicker`

**Files:** Modify `android/.../MainActivity.kt`; Create `lib/data/backup/document_picker.dart`; Test `test/data/document_picker_test.dart`.

**Produces:** `class DocumentPicker { Future<bool> saveAs(String path, {required String name, String mime = 'application/zip'}); Future<String?> open({List<String> mimes}); }` over `MethodChannel('aawara/files')` methods `saveAs {path,name,mime}` → bool, `open {mimes}` → String? (a copy in `<cache>/restore/`).

Kotlin: `ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT` with `CATEGORY_OPENABLE`, request codes 7101/7102, one pending `MethodChannel.Result` at a time (a second call while one is pending errors `busy`), copy on a background thread, reply on the main thread.

Tests (mock channel handler): arguments sent; cancel → false / null.

### Task 3: Settings › Backup

**Files:** Modify `lib/application/providers.dart`, `lib/presentation/screens/settings_screen.dart`; Test `test/widget/settings_backup_test.dart`.

**Produces:** `backupServiceProvider`, `documentPickerProvider`, `lastBackupProvider` (FutureProvider<DateTime?>), `void reloadAllData(WidgetRef ref)` (invalidates every repository provider and `lastBackupProvider`).

UI: section "Backup" between Records and About with rows `backup-now` ("Back up now", subtitle "Last backup: 27 Nov 2026" / "Never backed up") and `backup-restore` ("Restore from backup", "Replaces everything on this phone"). Restore: pick → inspect (error → snackbar "That file isn't an Aawara Run backup") → dialog "Restore backup?" body "From 27 Nov 2026 · 3 activities. This replaces all activities, records, shoes, goals and settings on this phone." buttons Cancel / `restore-confirm` "Restore" → blocked when recording ("Finish or discard your recording first") → restore → `reloadAllData` → `ensureConsistent` via `withRebuildProgress` → snackbar "Restored 3 activities".

Tests: back up calls picker.saveAs with the zip and shows "Backup saved" and the new last-backup date; cancelled save shows nothing; restore confirm path restores (fake service) and shows the snackbar; not-a-backup shows the error; restore while recording is refused.
