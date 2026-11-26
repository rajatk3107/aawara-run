# Phase 1 — Foundation & Five-Tab Shell Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Put the data model and app structure in place for the Strava-inspired rebuild: schema v3 (sport, activity details, shoes), a five-tab shell (Home · Maps · Record · Progress · You), a working Maps heatmap, and a You tab with profile and shoes.

**Architecture:** Additive Drift migration v2→v3, with schema dumps so the migration is verified. Pure-Dart domain types for sports and details. New repositories for gear and profile, wired through Riverpod. Existing screens are re-homed into the new tabs. RunScreen, RecordsScreen and HomeScreen are redesigned in Phases 2–3, not here.

**Tech Stack:** Flutter 3.44, Riverpod 2.6, Drift 2.28 (+ drift_dev schema tools), flutter_map 7, image_picker (new).

**Spec:** `docs/superpowers/specs/2026-11-26-strava-inspired-rebuild-design.md`

## Global Constraints

- The existing 185 tests stay green. `flutter test` must pass at the end of every task, and `flutter analyze` must report no errors.
- There is no git repo. Instead of committing, each task ends with the full suite green. The pre-rewrite snapshot is `.backup/pre-rewrite-2026-11-26.tar.gz`.
- Use Aawara Run's look only: `AppColors` (bg `0xFF0B0C0E`, lime `0xFFC6F51E`, …) and `AppFonts.display` = BarlowCondensed / `AppFonts.ui` = Inter. Do not use Strava names, wordmark or orange.
- Domain code (`lib/domain/**`) stays pure Dart, with no Flutter imports.
- Offline: no new network dependencies. Tiles use the existing cached tile stack.

## Review Focus

1. **Upgrading an install that already has runs (schema v2).** Every activity, point, split and PR must survive, and the new columns get defaults. → Task 1 migration test.
2. **Activities with 0–1 GPS points** (manual, or aborted early) on the heatmap must be skipped, not crash the map. → Task 4 `allTracks` test.
3. **Deleting a shoe that activities reference.** The activities stay, and their `gearId` becomes null. → Task 3 test.
4. **Profile photo file deleted or moved.** The avatar falls back to initials. → Task 5 widget test.
5. **Home "Quick start" after the tab reorder** must land on the Record tab (index 2), not Maps. → Task 3/5 shell test.

---

### Task 1: Schema v3 with verified migration

**Files:**
- Modify: `lib/data/database/tables.dart` (Activities columns, new `Gear` table)
- Modify: `lib/data/database/app_database.dart` (schemaVersion 3, `onUpgrade`, include `Gear` in `@DriftDatabase(tables: …)`)
- Create: `drift_schemas/drift_schema_v2.json`, `drift_schemas/drift_schema_v3.json` (generated)
- Create: `test/generated_migrations/` (generated)
- Test: `test/integration/migration_test.dart`

**Interfaces:**
- Produces: the Activities columns `sportType` (text, default `'run'`), `description` (text?), `privateNotes` (text?), `tag` (text?), `perceivedEffort` (int?), `gearId` (text?), `isManual` (bool, default false), `hideStartMeters` (real, default 0), `hideEndMeters` (real, default 0). A `Gear` table with `@DataClassName('GearRow')`: `id` text PK, `kind` text default `'shoe'`, `name` text, `brand` text?, `model` text?, `startingMeters` real default 0, `alertMeters` real default 700000, `isDefault` bool default false, `retiredAt` dateTime?, `createdAt` dateTime.

- [ ] **Step 1: Dump the current v2 schema before touching tables**
  Run: `dart run drift_dev schema dump lib/data/database/app_database.dart drift_schemas/`
  Expected: `drift_schemas/drift_schema_v2.json` exists.
- [ ] **Step 2: Add the columns and `Gear` table, bump `schemaVersion` to 3, and in `onUpgrade` handle `from < 3` with `m.addColumn` for each new column plus `m.createTable(gear)`.** Keep the existing `from < 2` branch.
- [ ] **Step 3: Regenerate code and schemas**
  Run: `dart run build_runner build --delete-conflicting-outputs && dart run drift_dev schema dump lib/data/database/app_database.dart drift_schemas/ && dart run drift_dev schema generate drift_schemas/ test/generated_migrations/`
  Expected: `drift_schema_v3.json` and `test/generated_migrations/schema.dart` exist.
- [ ] **Step 4: Write the migration test**

```dart
// test/integration/migration_test.dart
test('v2 to v3 keeps existing activities and fills new defaults', () async {
  final schema = await verifier.schemaAt(2);
  schema.rawDatabase.execute(
    "INSERT INTO activities (id, name, started_at, distance_meters) "
    "VALUES ('a1', 'Morning Run', 1767254400, 5030.0)");
  final db = AppDatabase.forTesting(schema.newConnection());
  await verifier.migrateAndValidate(db, 3);
  final row = await (db.select(db.activities)..where((a) => a.id.equals('a1'))).getSingle();
  expect(row.name, 'Morning Run');
  expect(row.distanceMeters, 5030.0);
  expect(row.sportType, 'run');
  expect(row.isManual, isFalse);
  expect(row.hideStartMeters, 0);
  expect(await db.select(db.gear).get(), isEmpty);
  await db.close();
});
```
  `verifier = SchemaVerifier(GeneratedHelper())` is set in `setUpAll`. If `forTesting` only accepts `QueryExecutor`, widen it to accept `QueryExecutor` (a `DatabaseConnection` is one).
- [ ] **Step 5: Run**: `flutter test test/integration/migration_test.dart`. Expected: PASS. Then `flutter test`: all green.

---

### Task 2: Sport types, activity tags and details (domain)

**Files:**
- Create: `lib/domain/models/sport.dart`
- Create: `lib/domain/models/activity_details.dart`
- Test: `test/engines/sport_test.dart`

**Interfaces:**
- Produces:
  - `enum SportCategory { foot, cycle, fitness, water, other }`.
  - `enum SportType` with fields `final String id; final String label; final SportCategory category; final bool recordsWithGps; final bool countsTowardRunRecords; final bool showsSpeed;` and `static SportType fromId(String? id)`. Unknown or null returns `SportType.run`.
    - Values (id → label): `run`→Run, `trail_run`→Trail Run, `walk`→Walk, `hike`→Hike, `wheelchair`→Wheelchair, `ride`→Ride, `mountain_bike_ride`→Mountain Bike Ride, `gravel_ride`→Gravel Ride, `e_bike_ride`→E-Bike Ride, `workout`→Workout, `weight_training`→Weight Training, `hiit`→HIIT, `yoga`→Yoga, `swim`→Swim, `elliptical`→Elliptical, `stair_stepper`→Stair Stepper.
    - GPS = foot and cycle types. Run records = run and trail_run only. Speed = cycle types.
  - `static List<SportType> get gpsTypes`.
  - `enum ActivityTag { race('race','Race'), longRun('long_run','Long Run'), workout('workout','Workout'), recovery('recovery','Recovery'), commute('commute','Commute'), treadmill('treadmill','Treadmill'), withPet('with_pet','With Pet'), withKid('with_kid','With Kid'), forACause('for_a_cause','For a Cause') }` with `id`, `label`, `static ActivityTag? fromId(String?)`.
  - `class ActivityDetails { final String name; final SportType sport; final String? description; final String? privateNotes; final ActivityTag? tag; final int? perceivedEffort; final String? gearId; final double hideStartMeters; final double hideEndMeters; ActivityDetails copyWith(...); }`.
    - The constructor asserts nothing. Validation lives in `ActivityDetails.validate()`, which throws `ArgumentError` when `perceivedEffort` is outside 1..10 or either hide value is outside 0..1000.

- [ ] **Step 1: Write the failing tests**

```dart
test('every sport round-trips through its id', () {
  for (final s in SportType.values) { expect(SportType.fromId(s.id), s); }
});
test('unknown or null id falls back to run', () {
  expect(SportType.fromId('kitesurf'), SportType.run);
  expect(SportType.fromId(null), SportType.run);
});
test('only run and trail run count toward run records', () {
  expect(SportType.values.where((s) => s.countsTowardRunRecords),
      [SportType.run, SportType.trailRun]);
});
test('cycling shows speed, running shows pace', () {
  expect(SportType.ride.showsSpeed, isTrue);
  expect(SportType.run.showsSpeed, isFalse);
});
test('gps types exclude gym sports', () {
  expect(SportType.gpsTypes, isNot(contains(SportType.weightTraining)));
  expect(SportType.gpsTypes, contains(SportType.hike));
});
test('details validation rejects effort 0 and 11 and hide > 1000 m', () {
  const base = ActivityDetails(name: 'Run', sport: SportType.run);
  expect(() => base.copyWith(perceivedEffort: 0).validate(), throwsArgumentError);
  expect(() => base.copyWith(perceivedEffort: 11).validate(), throwsArgumentError);
  expect(() => base.copyWith(hideStartMeters: 1200).validate(), throwsArgumentError);
  base.copyWith(perceivedEffort: 7, hideStartMeters: 200).validate(); // no throw
});
test('tag ids round-trip and unknown is null', () {
  for (final t in ActivityTag.values) { expect(ActivityTag.fromId(t.id), t); }
  expect(ActivityTag.fromId('nope'), isNull);
});
```
- [ ] **Step 2: Run** `flutter test test/engines/sport_test.dart`. Expected: FAIL (types not defined).
- [ ] **Step 3: Implement the two model files** as specified in Interfaces.
- [ ] **Step 4: Run** the same test. Expected: PASS. Then `flutter test`: all green.

---

### Task 3: Repositories for details, gear and profile, plus the five-tab shell

**Files:**
- Modify: `lib/data/repositories/activity_repository.dart` (add `detailsFor`, `updateDetails`)
- Create: `lib/data/repositories/gear_repository.dart`
- Create: `lib/data/repositories/profile_repository.dart`
- Modify: `lib/application/providers.dart` (new providers)
- Create: `lib/presentation/app_tabs.dart`
- Modify: `lib/presentation/app_shell.dart` (five tabs, Record centre button)
- Modify: every `selectedTabProvider` writer (`grep -rn "selectedTabProvider" lib`) to use `AppTab` constants
- Test: `test/integration/repositories_v3_test.dart`, `test/widget/app_shell_test.dart`

**Interfaces:**
- Consumes: `ActivityDetails`, `SportType`, `ActivityTag` (Task 2); `GearRow` and the new columns (Task 1).
- Produces:
  - `ActivityRepository.detailsFor(String id) → Future<ActivityDetails?>`.
  - `ActivityRepository.updateDetails(String id, ActivityDetails d) → Future<void>`. It calls `d.validate()` first and writes `name`, `sportType`, `description`, `privateNotes`, `tag`, `perceivedEffort`, `gearId` and the hide values.
  - `class GearWithDistance { final GearRow gear; final double totalMeters; bool get alertReached => totalMeters >= gear.alertMeters; }`.
  - `GearRepository(AppDatabase)`, with these methods:
    - `addShoe({required String name, String? brand, String? model, double startingMeters = 0, double alertMeters = 700000, bool makeDefault = false}) → Future<String>`
    - `update(GearRow row) → Future<void>`
    - `setDefault(String id)`: exactly one default
    - `retire(String id)`, `unretire(String id)`
    - `delete(String id)`: nulls `activities.gearId` first, in one transaction
    - `defaultShoe() → Future<GearRow?>`: ignores retired shoes
    - `watchShoes({bool includeRetired = false}) → Stream<List<GearWithDistance>>`, where total = `startingMeters` + the sum of `activities.distanceMeters` with that `gearId`
  - `class Profile { final String displayName; final String? photoPath; final double? weightKg; }`. The default `displayName` is `'Runner'`.
  - `ProfileRepository(AppDatabase)`: `load() → Future<Profile>` and `save(Profile p) → Future<void>`.
    - `save` throws `ArgumentError` if `weightKg` is outside 20..300 or the trimmed name is empty.
    - Storage keys in `user_settings`: `profile.name`, `profile.photo`, `profile.weight`.
  - Providers: `gearRepositoryProvider`, `profileRepositoryProvider`, `shoesProvider` (`StreamProvider<List<GearWithDistance>>`), `profileProvider` (`FutureProvider<Profile>`; invalidate it after saving).
  - `abstract final class AppTab { static const home = 0, maps = 1, record = 2, progress = 3, you = 4; }` in `app_tabs.dart`.

- [ ] **Step 1: Write the failing repository tests** (in-memory DB via `AppDatabase.forTesting(NativeDatabase.memory())`; insert activities through `ActivityRepository.saveCompleted` with a `SimRoute` track, as `best_efforts_test.dart` does):

```dart
test('updateDetails persists every field and detailsFor reads it back', ...);
  // sport trailRun, tag race, effort 8, notes 'legs heavy', hideStart 200, hideEnd 150, gearId
test('updateDetails rejects effort 11 and leaves the row unchanged', ...);
test('shoe total = starting km + distance of runs using it', ...);
  // addShoe(startingMeters: 100000); two 5 km runs with gearId → totalMeters == 110000
test('alertReached flips at the alert distance', ...);
  // alertMeters: 105000 with the runs above → alertReached true
test('setDefault leaves exactly one default and defaultShoe skips retired', ...);
test('deleting a shoe keeps its activities and clears their gearId', ...);
test('profile defaults to Runner and round-trips name, photo and weight', ...);
test('profile save rejects weight 15 and blank name', ...);
```
- [ ] **Step 2: Run** `flutter test test/integration/repositories_v3_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** the repository methods and providers as specified.
- [ ] **Step 4: Run.** Expected: PASS.
- [ ] **Step 5: Write the failing shell tests.** Pump `ProviderScope(overrides: [databaseProvider.overrideWithValue(AppDatabase.forTesting(NativeDatabase.memory()))], child: MaterialApp(theme: AppTheme.dark(), home: AppShell()))`:

```dart
testWidgets('bottom bar shows Home, Maps, Record, Progress, You left to right', ...);
  // getCenter(find.text(label)).dx strictly increasing in that order
testWidgets('Record sits in the middle as the lime circle', ...);
  // find.byKey(const Key('tab-record')) is a decorated circle with AppColors.lime
testWidgets('setting selectedTabProvider to AppTab.record shows the run screen', ...);
testWidgets('Progress tab shows the records list and You tab shows the profile name', ...);
```
- [ ] **Step 6: Implement the shell:**
  - The `IndexedStack` children in `AppTab` order: `HomeScreen`, `HeatmapScreen` (Task 4; until then a `SizedBox` with key `maps-placeholder`), `RunScreen`, `RecordsScreen`, `YouScreen` (Task 5; until then the existing `HistoryScreen`).
  - The Record nav item is a 52 px lime circle (`Key('tab-record')`) with a black play/record glyph and the label "Record".
  - Replace every numeric tab index in `lib/` with `AppTab.*`.
- [ ] **Step 7: Run** `flutter test`. Expected: all green, including the new shell tests.

---

### Task 4: Maps heatmap

**Files:**
- Create: `lib/domain/engines/track_sampler.dart`
- Create: `lib/domain/models/activity_track.dart`
- Modify: `lib/data/repositories/activity_repository.dart` (add `allTracks`)
- Create: `lib/presentation/screens/heatmap_screen.dart`
- Modify: `lib/presentation/app_shell.dart` (use `HeatmapScreen`)
- Test: `test/engines/track_sampler_test.dart`, `test/integration/all_tracks_test.dart`, `test/widget/heatmap_screen_test.dart`

**Interfaces:**
- Produces:
  - `List<GpsPoint> downsampleTrack(List<GpsPoint> points, {double minSpacingMeters = 15})`. It keeps the first point, every point at least `minSpacingMeters` from the last kept point, and always the last point.
  - `class ActivityTrack { final String activityId; final String name; final SportType sport; final DateTime startedAt; final List<GpsPoint> points; }`.
  - `String? nearestTrackId(List<ActivityTrack> tracks, double lat, double lon, {double maxMeters = 30})` uses point-to-segment distance via `core/utils/geo.dart`.
  - `ActivityRepository.allTracks({double minSpacingMeters = 15}) → Future<List<ActivityTrack>>`. It skips activities with fewer than 2 points and orders by `startedAt` ascending.
  - `heatmapTracksProvider`: `FutureProvider<List<ActivityTrack>>`, refreshed when `activitiesProvider` changes.

- [ ] **Step 1: Write the failing tests:**

```dart
test('1 km straight at 1 m spacing keeps ~67 points incl. first and last', ...); // 60..75, first/last identical
test('empty in, empty out; one point in, one point out', ...);
test('no two kept points (except last) are closer than the spacing', ...);
test('nearestTrackId returns the track within 30 m and null beyond', ...);
test('allTracks skips activities with fewer than 2 points', ...); // save one with 1 point, one with a full track → length 1
```
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement** the sampler, nearest-track function, `allTracks` and the provider.
- [ ] **Step 4: Implement `HeatmapScreen`:**
  - `FlutterMap` using the same tile-source and cache selection as `RouteMapView` (read `route_map_view.dart` and reuse its tile-layer builder; extract it into a shared function if it's private).
  - A `PolylineLayer` with one polyline per track: `AppColors.lime` at 0.35 opacity, stroke width 3. Overlaps build up brighter, which is the heat.
  - The camera fits the bounds of all tracks.
  - Sport filter chips appear only for sports present ("All" plus each sport).
  - `onTap` → `nearestTrackId` → push `ActivityDetailScreen(activityId: …)`.
  - When offline or the tile fetch fails, keep the polylines over `AppColors.bg`.
  - **Empty state:** heading "Your runs will light up this map", body "Every run you record is drawn here. Routes you repeat glow brighter.", and a lime "Start a run" button that sets `selectedTabProvider` to `AppTab.record`.
- [ ] **Step 5: Widget test**: `testWidgets('heatmap shows the empty state with no activities', ...)` finds the heading text and the "Start a run" button.
- [ ] **Step 6: Run** `flutter test`. Expected: all green.

---

### Task 5: You tab with profile and shoes

**Files:**
- Modify: `pubspec.yaml` (add `image_picker: ^1.1.2`)
- Create: `lib/presentation/screens/you_screen.dart`
- Create: `lib/presentation/screens/profile_edit_screen.dart`
- Create: `lib/presentation/screens/shoe_edit_screen.dart`
- Create: `lib/presentation/widgets/profile_avatar.dart`
- Create: `lib/presentation/widgets/activity_list.dart` (extract the list body out of `history_screen.dart`; `HistoryScreen` keeps working by wrapping it)
- Modify: `lib/presentation/app_shell.dart` (use `YouScreen`)
- Test: `test/widget/you_screen_test.dart`

**Interfaces:**
- Consumes: `profileProvider`, `shoesProvider`, `ProfileRepository`, `GearRepository` (Task 3); `activitiesProvider`.
- Produces: `ProfileAvatar({required Profile profile, double size = 64})`. It shows a `FileImage` when `photoPath` exists on disk, otherwise initials in Barlow Condensed on `AppColors.surfaceHigh`.

- [ ] **Step 1: Write the failing widget tests** (in-memory DB override; seed with repositories):

```dart
testWidgets('header shows name, activity count and total distance', ...); // "Runner", "2 activities", "10.0 km"
testWidgets('avatar falls back to initials when the photo file is missing', ...); // photoPath '/nope.jpg' → text 'R'
testWidgets('a shoe past its alert distance shows "Replace soon"', ...);
testWidgets('profile edit shows an error for weight 15', ...); // error text 'Enter a weight between 20 and 300 kg'
testWidgets('Activities and Shoes segments switch content', ...);
```
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement `YouScreen`:**
  - App bar: title "You", settings icon opening `SettingsScreen`.
  - Header: avatar, name, "N activities · X km".
  - "Edit profile" outlined button.
  - Segmented control **Activities | Shoes**.
    - Activities uses `ActivityList`.
    - Shoes is a list of cards: name, brand/model, total km, a progress bar toward the alert, and a "Replace soon" warning chip in `AppColors.warning` once `alertReached`. Retired shoes sit under a collapsible "Retired" header. There's an "Add shoe" button.
- [ ] **Step 4: Implement `ProfileEditScreen`:**
  - Fields: name, weight (kg, decimal), and photo (via `ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800)`, copied to `<appDocs>/profile/avatar.jpg`).
  - Save calls `ProfileRepository.save` and invalidates `profileProvider`.
  - Validation errors show inline. The weight error text is fixed: "Enter a weight between 20 and 300 kg".
- [ ] **Step 5: Implement `ShoeEditScreen`:**
  - Fields: name (required), brand, model, starting distance (km), alert distance (km, default 700), and a "Default for new runs" switch.
  - Actions: Retire / Unretire, and Delete with an in-page confirm row (no `AlertDialog`-only flows).
- [ ] **Step 6: Android photo permission check.** `image_picker` on Android 13+ uses the system Photo Picker, so no manifest permission is needed. Confirm `flutter build apk --debug` succeeds.
- [ ] **Step 7: Run** `flutter test` (all green) and `flutter analyze` (no errors).

---

## Phase checkpoint
- `flutter test`: all suites green; the count is above 185 plus the new tests.
- `flutter analyze`: no errors.
- Install on the S23 (`flutter run -d R5CW6032B8A`) and check by hand:
  - The five tabs are present.
  - The heatmap shows existing runs, and tapping a track opens it.
  - The profile can be edited.
  - A shoe can be added.
  - The Record tab still records a run, using the existing screen.
