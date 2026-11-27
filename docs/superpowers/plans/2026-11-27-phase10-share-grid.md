# Phase 10 — Share grid, more designs, real-map cards, replay video Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** A Strava-style grid of share designs (more of them), real maps behind map cards, copy to clipboard, and an animated replay video.

**Architecture:** A `StaticMapRenderer` stitches cached tiles into one `ui.Image` for a route's bounds (Web Mercator); map cards draw it with the route projected on top. The share screen becomes a 2-column grid of live `ShareCard`s with a slim action row. The replay video is painted frame by frame with `dart:ui` (`ReplayFramePainter`) and encoded to MP4 by Android `MediaCodec` through `aawara/video`.

**Tech Stack:** Flutter/dart:ui, Dio + dio_cache_interceptor (shared tile store), Kotlin MediaCodec/MediaMuxer, FileProvider.

**Spec:** `docs/superpowers/specs/2026-11-27-round2-backup-photos-trophies-maps-sharing-design.md` (Phase 10).

## Global Constraints

- Cards stay 360×640 logical, exported at 3× (1080×1920). Video is 720×1280, 30 fps, 8 s of motion + 1.5 s hold.
- Share maps use Light (`esriLight`) by default and Dark (`esriDark`) when the Dark background is chosen; the tile credit is printed on the card.
- No Strava names, wordmarks or phrases; our wordmark "AAWARA RUN".
- The route and replay respect the activity's hide-start/hide-end distances.
- With no network the map designs fall back to the drawn grid.

## Review Focus

- Capturing a map card before its tiles load must not export the blank fallback: sharing waits for the map first.
- A tile that fails mid-render returns null (fallback), never a half-drawn map.
- The video export can be cancelled and leaves no partial file; the encoder is always finished or released.
- Grid previews of 18+ live cards must not decode full-size photos per tile (cacheWidth).
- A PR share (from Best Efforts) still opens with the medal selected.

---

### Task 1: Static real map

**Files:** Modify `lib/data/maps/tile_sources.dart` (`labelsUrlFor`), `lib/data/maps/tile_cache.dart` (`fetchBytes`); Create `lib/data/maps/static_map.dart`; Modify `providers.dart` (`tileFetcherProvider`, `staticMapProvider`); Test `test/data/static_map_test.dart`.

**Produces:** `typedef TileFetch = Future<Uint8List?> Function(String url)`; `class StaticMap { ui.Image image; Size size; Offset Function(double lat, double lon) project; String attribution; }`; `class StaticMapRenderer { StaticMapRenderer(TileFetch fetch); Future<StaticMap?> render(List<RoutePoint> route, {required Size size, required TileSource source, double pixelRatio = 3, EdgeInsets padding}); }`; `class StaticMapKey(activityId, Size size, String sourceId, EdgeInsets padding)` (value equality); `staticMapProvider` FutureProvider.family<StaticMap?, StaticMapKey>.

Tests: projection keeps the route inside the padded box with the right aspect; every tile covering the image is requested once, labels after base; one failed tile → null; the image is size×pixelRatio.

### Task 2: More designs + real map on map designs

**Files:** Modify `share_template.dart`, `share_card.dart`, `share_data.dart` (`track`, `elevations`), `share_data_loader.dart`, `route_privacy.dart` (`visibleTrack`); Create `lib/presentation/share/share_map.dart` (`ShareMapView`); Tests `test/widget/share_card_test.dart`, `test/engines/route_privacy_test.dart`, `test/integration/share_data_loader_test.dart`.

New templates: `dottedList` 'Dotted list', `bigStack` 'Big numbers', `routeBehind` 'Stats on route', `sideways` 'Sideways', `routeWordmark` 'Route + name', `elevation` 'Elevation', `mapFull` 'Full map' (opaque), `mapStory` 'Map story' (opaque), `replay` 'Replay' (video). `mapCard` draws `ShareMapView`.

Tests: every template renders without overflow for a run, a ride and a manual activity; availability (elevation needs ≥2 elevations, map/replay need a route); map designs show the map image when the provider has one and the grid when null; visibleTrack trims like visibleRoute.

### Task 3: The share grid

**Files:** Rewrite `lib/presentation/screens/share_activity_screen.dart`; Create `lib/presentation/screens/share_preview_screen.dart`; Modify `share_targets.dart` (`ShareTarget.copy`, `waitFor`), `share_service.dart` (`copyImage`, mime-aware `saveToGallery`/`toPackage`/`instagramStory`), `MainActivity.kt` (`copyImage`, video in story/gallery); Tests `test/widget/share_activity_screen_test.dart`, `test/data/share_service_test.dart`.

Keys: `share-tile-<template>`, `share-selected` (check on the selected tile), `share-background` (menu: `bg-transparent` Clear, `bg-dark` Dark, `bg-photo` Photo…), `athlete-toggle`, targets `target-instagram`, `target-whatsapp`, `target-save`, `target-copy`, `target-more`, `target-gpx`. Photo sheet lists the activity's photos (`bg-activity-photo-<i>`) then `bg-gallery`.

Tests: one tile per available template; tap selects; Save/More/Copy send the selected design; tapping the selected tile opens the big preview; Dark switches the map style used by map designs; the PR route opens with the medal selected; an activity photo becomes the background.

### Task 4: Replay video

**Files:** Create `lib/presentation/share/replay_frame_painter.dart`, `lib/data/share/video_encoder.dart`, `lib/application/replay_video_exporter.dart`; Modify `MainActivity.kt` (`aawara/video`), `share_activity_screen.dart` (Replay tile animates; actions export first with a cancellable progress dialog); Tests `test/application/replay_video_exporter_test.dart`, `test/widget/replay_frame_painter_test.dart`.

**Produces:** `abstract class VideoEncoder { Future<void> start(String path, {required int width, required int height, required int fps, int bitrate}); Future<void> addFrame(Uint8List rgba); Future<void> finish(); Future<void> cancel(); }`, `ReplayVideoExporter({required VideoEncoder encoder, required Future<Directory> Function() tempDir})` with `Future<String?> export(ShareData data, {StaticMap? map, void Function(double)? onProgress, bool Function()? isCancelled})`.

Tests: export starts at 720×1280×30 fps, adds 285 frames of 720×1280×4 bytes, finishes and returns an .mp4 path; cancelling mid-way calls cancel and returns null; the painter paints frames at 0, 0.5 and 1 without throwing and shows distance/pace text at the end.
