# Phase 4 — Sharing Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Share any activity, PR or month as a 1080×1920 image. The image can be transparent, sit on a photo, or be opaque. It can go to Instagram Stories, WhatsApp, the share sheet or the gallery, and the route is trimmed for privacy.

**Architecture:**
- A pure domain layer builds `ShareData` from an activity and trims the route by the activity's hide distances.
- Cards are ordinary Flutter widgets laid out at 360×640 logical pixels. A `RepaintBoundary` captures them at pixel ratio 3, giving 1080×1920.
- `ShareService` hides the targets:
  - `share_plus` for the system sheet, which works on Android and iOS;
  - a small Android `MethodChannel` (`aawara/share`) for Instagram, WhatsApp and the gallery;
  - a fallback to the share sheet whenever the channel or the target app is missing.

**Tech Stack:** Flutter 3.44, Riverpod 2.6, Drift, `share_plus` (new), `image_picker` (existing), Kotlin `MainActivity` with `androidx.core` `FileProvider`.

**Spec:** `docs/superpowers/specs/2026-11-26-strava-inspired-rebuild-design.md` (Sharing §4, anti-goals).

## Global Constraints

- Cards are exported at exactly **1080×1920**, and most have a **transparent** background.
- Ten original templates:
  - Stats line
  - Stats grid
  - Route + stats
  - Route only
  - PR medal
  - Splits bars
  - Ticket
  - Stat chips
  - Map card (opaque)
  - Story card with an empty link-sticker area
- No Strava names, wordmark or orange. Use our palette: lime `#C6F51E` on dark `#0B0C0E`, Barlow Condensed and Inter.
- **Anti-goal:** a shared image never shows the hidden start or end of a route.
- Profile name and photo appear on cards by default, and a toggle hides them.
- iOS must compile. Android is the target.
- All existing tests stay green.

## Review Focus

1. **Hide distances longer than the run.** The route is empty and the route templates are unavailable; nothing crashes. → Task 1 test.
2. **Manual activity (no track, no splits).** Only the stats templates are offered. → Task 2 test.
3. **Instagram not installed, or a platform without the channel (iOS, tests).** Falls back to the share sheet. → Task 3 test.
4. **The user cancels the photo picker.** The background is unchanged. → Task 4 test.
5. **A month with no activities.** The recap shows zeros and is still shareable. → Task 5 test.

---

### Task 1: Share data and route privacy

**Files:**
- Create: `lib/domain/engines/route_privacy.dart`, `lib/domain/models/share_data.dart`, `lib/application/share_data_loader.dart`
- Modify: `lib/application/providers.dart` (`shareDataProvider` family by activity id)
- Test: `test/engines/route_privacy_test.dart`, `test/integration/share_data_loader_test.dart`

**Interfaces:**
- Produces:
  - `List<RoutePoint> visibleRoute(List<TrackPoint> track, {double hideStartMeters = 0, double hideEndMeters = 0})`. `RoutePoint` is `(double lat, double lon)` as a record typedef.
  - `ShareData` fields:
    - `activityId`, `name`, `sport`, `startedAt`;
    - `distanceMeters`, `moving`, `elevationGain`, `avgPaceSecondsPerKm`, `avgSpeedKmh`, `calories`;
    - `route` (`List<RoutePoint>`);
    - `splits` (`List<Duration>`, full km or mile splits only);
    - `prs` (`List<SharePr>`, each with label and seconds, rank-1 efforts only);
    - `athleteName`, `athletePhotoPath`, `useMiles`, `isManual`.
  - `Future<ShareData?> loadShareData(ActivityRepository, ProfileRepository, String id, {bool useMiles})`.

- [ ] **Step 1:** Write the failing tests.
  - `visibleRoute` on a straight 2 km track with 200 m hidden at each end. The first point is ≥ 200 m from the start, the last is ≤ 1800 m, and the visible points are in order.
  - Hide 0/0 returns every point.
  - Hide 1500 + 1500 on a 2 km track returns an empty list.
  - Loader on a recorded 2.2 km run saved with `hideStartMeters: 300`:
    - the first route point is ≥ 300 m along the track;
    - `splits.length == 2` (km);
    - `prs` contains `1K` and `2K`;
    - `athleteName` comes from the profile.
  - Loader on a manual activity: `route` and `splits` are empty and `isManual` is true.
- [ ] **Step 2:** Run. Expected: FAIL, the files don't exist.
- [ ] **Step 3:** Implement.
  - Keep points where `cumulativeMeters >= hideStart && cumulativeMeters <= total - hideEnd`.
  - Return an empty list when fewer than 2 points remain.
- [ ] **Step 4:** Run. Expected: PASS, and the suite stays green.
- [ ] **Step 5:** Commit `phase4: share data and route privacy`.

### Task 2: Card templates and capture

**Files:**
- Create: `lib/presentation/share/share_template.dart` (enum, labels, `isOpaque`, `availableFor(ShareData)`)
- Create: `lib/presentation/share/share_card.dart` (`ShareCard(template, data, {showAthlete})`, 360×640)
- Create: `lib/presentation/share/share_route_painter.dart`
- Create: `lib/presentation/share/card_capture.dart` (`Future<Uint8List> capturePng(GlobalKey key)`)
- Test: `test/widget/share_card_test.dart`

**Behaviour:**
- **Availability:**
  - Route templates need `route.length >= 2`.
  - PR medal needs `prs.isNotEmpty`.
  - Splits needs `splits.length >= 2`.
  - Map card needs a route.
  - The rest are always offered.
- **Opacity:** Map card, Story card and Ticket are opaque. The others are transparent.
- **Map card** draws an abstract dark grid behind the route, not map tiles.

**Ruling:** tiles near the start would reveal the area around home, and tile capture is unreliable offline.

- [ ] **Step 1:** Write the failing tests.
  - Every template renders with full data at 360×640 with no overflow.
  - A manual activity's available set is {statsLine, statsGrid, ticket, chips, story}.
  - `capturePng` returns a 1080×1920 PNG.
  - A transparent template's corner pixel has alpha 0.
  - The opaque map card's corner pixel has alpha 255.
  - `showAthlete: false` hides the athlete name.
- [ ] **Steps 2–5:** run, implement, run green, then commit `phase4: share card templates and capture`.

### Task 3: Share targets

**Files:**
- Create: `lib/data/share/share_service.dart` (`ShareService` with `shareSheet(path, {text, mime})`, `instagramStory(path)`, `whatsApp(path)`, `saveToGallery(path)` returning `ShareOutcome`)
- Modify: `lib/application/providers.dart` (`shareServiceProvider`)
- Modify: `android/app/src/main/kotlin/com/aawara/aawara_run/MainActivity.kt`
- Modify: `android/app/src/main/AndroidManifest.xml` (FileProvider and package `<queries>` for Instagram and WhatsApp)
- Create: `android/app/src/main/res/xml/share_paths.xml`
- Modify: `android/app/build.gradle.kts` (`androidx.core`)
- Modify: `pubspec.yaml` (`share_plus`)
- Create: `lib/core/config/share_config.dart` (`facebookAppId = ''`)
- Test: `test/data/share_service_test.dart`

**Channel methods:**
- `toPackage {path, package, mime}` returns `true` when started and `false` when the app is missing.
- `instagramStory {path, appId}`:
  - with an app id, it uses `com.instagram.share.ADD_TO_STORY`;
  - without one, it sends `ACTION_SEND` to `com.instagram.android`, which opens Instagram's own picker where Story is one choice;
  - it returns `false` when Instagram is missing.
- `saveToGallery {path, name}` uses MediaStore `Pictures/Aawara Run` and returns `true`.

**Ruling:** without a Facebook App ID, the official Stories intent is refused. The ACTION_SEND path works today, and adding an id later switches to the direct intent.

- [ ] **Step 1:** Write the failing tests with a mocked `MethodChannel` and a fake sheet sharer.
  - Instagram returning `false` falls back to the sheet and gives `ShareOutcome.sheet`.
  - `MissingPluginException` falls back to the sheet.
  - Gallery `true` gives `ShareOutcome.saved`.
  - WhatsApp passes the package `com.whatsapp`.
- [ ] **Steps 2–5:** run, implement (Dart and Kotlin), run green, run `flutter build apk --debug`, then commit `phase4: share targets`.

### Task 4: Share screen and entry points

**Files:**
- Create: `lib/presentation/screens/share_activity_screen.dart` (`ShareActivityScreen(activityId, {initialTemplate})`)
- Modify: `lib/presentation/screens/activity_detail_screen.dart`
  - The share button opens `ShareActivityScreen`.
  - GPX export moves to an overflow item that shares a `.gpx` file through the share sheet.
- Modify: `lib/presentation/screens/save_activity_screen.dart` (after a new recording is saved, the summary offers "Share")
- Test: `test/widget/share_activity_screen_test.dart`

**Behaviour:**
- **Preview:** a 9:16 preview, with a checkerboard behind transparent cards.
- **Template strip:** only the available templates.
- **Background chips:**
  - Transparent
  - Photo (`image_picker`, gallery)
  - Dark
- With a photo, the card becomes a draggable and pinch-scalable sticker (scale 0.4–2.5) over a cover-fit photo. The whole composition is what gets captured.
- **Toggle:** "Show my name and photo".
- **Targets:** Instagram Story, WhatsApp, Share…, Save, GPX.
- **Feedback:**
  - Saving shows the snackbar "Saved to Photos".
  - A fallback shows nothing extra, because the share sheet is the feedback.

- [ ] **Step 1:** Write the failing tests with a fake `ShareService` and a fake image picker hook.
  - Template chips switch the preview.
  - Save calls `saveToGallery` with an existing `.png` path.
  - Instagram calls `instagramStory`.
  - GPX calls `shareSheet` with a `.gpx` path.
  - Turning the name toggle off removes the name.
  - A cancelled photo pick keeps the transparent background.
- [ ] **Steps 2–5:** run, implement, run green, then commit `phase4: share screen`.

### Task 5: Monthly recap

**Files:**
- Create: `lib/domain/engines/monthly_recap.dart`
  - `MonthlyRecap.compute(List<ActivityFacts>, DateTime month)` returns `RecapStats`.
  - `RecapStats` fields: `distance`, `moving`, `count`, `elevation`, `activeDays`, `longest`, `perDay` (a list of metres), and `previous` (the same stats for the month before).
- Create: `lib/presentation/screens/monthly_recap_screen.dart`
  - Month switcher.
  - Opaque recap card at 360×640.
  - Toggles for "Profile photo" and "Compare to last month".
  - The same targets row as Task 4, without GPX.
- Modify: `lib/presentation/screens/progress_screen.dart` (a "Monthly recap" card)
- Test: `test/engines/monthly_recap_test.dart`, `test/widget/monthly_recap_screen_test.dart`

- [ ] **Step 1:** Write the failing tests.
  - The month's totals, active days and longest activity.
  - Activities from other months are ignored.
  - An empty month gives zeros.
  - The screen shows the total.
  - The compare toggle hides the "vs" line.
  - Share calls the service.
- [ ] **Steps 2–5:** run, implement, run green, then commit `phase4: monthly recap`.

### Task 6: Share a PR

**Files:**
- Modify: `lib/presentation/screens/best_efforts_screen.dart`. A share action in the app bar opens `ShareActivityScreen(activityId: fastest.activityId, initialTemplate: ShareTemplate.prMedal, prLabel: label)`.
- Modify: `share_activity_screen.dart` and `share_card.dart`. `prLabel` picks which PR the medal shows.
- Test: add to `test/widget/best_efforts_screen_test.dart`.

- [ ] **Step 1:** Write the failing test. Tapping `Key('share-pr')` opens `ShareActivityScreen` with the PR medal selected and the 5K time on the card.
- [ ] **Steps 2–5:** run, implement, run green, then commit `phase4: share a PR`.
