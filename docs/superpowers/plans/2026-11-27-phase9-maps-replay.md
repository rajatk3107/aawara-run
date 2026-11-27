# Phase 9 — Real maps & in-app replay Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Route maps that look like real maps and follow the Map style setting, plus a play button that replays the route with distance, time and pace at each moment.

**Architecture:** `TileSource` gains an optional labels layer and two Esri styles; `RouteMapView` draws the labels layer and an optional replay progress; a pure `ReplayTimeline` turns a track into frames by moving time; the activity map header drives an `AnimationController`.

**Tech Stack:** flutter_map 7, Riverpod.

**Spec:** `docs/superpowers/specs/2026-11-27-round2-backup-photos-trophies-maps-sharing-design.md` (Phase 9).

## Global Constraints

- Stored `map_style` values `dark`, `light` (Street/OSM), `terrain` keep their meaning; new values `grey` (label "Light") and `satellite`.
- Esri labels: `Canvas/World_Dark_Gray_Reference`, `Canvas/World_Light_Gray_Reference`, `Reference/World_Boundaries_and_Places` (satellite). Base maxZoom 16 (grey canvases), 19 (imagery).
- Replay lasts 12 s at 1×; 2× halves it. Pauses are skipped (frames are by moving time).
- When "Use online maps" is off every route map uses the drawn fallback.

## Review Focus

- A track whose moving time never advances (manual edits, one fix) must not divide by zero: replay frames fall back to distance.
- Scrubbing to 0 and to 1 gives the start (0 m) and the full distance/time.
- Switching style on the activity map saves the setting and every map follows it.
- A dark labels layer must not cover the route (route drawn above labels).
- Leaving the screen mid-replay disposes the controller (no ticker leak).

---

### Task 1: Styles with labels; every map follows the setting; layers button

**Files:** Modify `lib/data/maps/tile_sources.dart`, `lib/presentation/widgets/route_map_view.dart` (labels layer, `offline` flag), `run_summary_screen.dart`, `activity_detail_screen.dart` (source from settings, `map-layers` button + sheet `map-style-<name>`), `settings_screen.dart` (labels fit five styles); Create `lib/presentation/widgets/map_style_sheet.dart`; Tests `test/engines/maps_test.dart`, `test/widget/route_map_view_test.dart`, `test/widget/map_style_test.dart`.

**Produces:** `TileSource.labelsUrlTemplate` (String?), `TileSource.esriLight`, `TileSource.esriSatellite`, `MapStyle.grey`, `MapStyle.satellite`, `RouteMapView({..., bool offline = false, double? replayProgress})`, `Future<MapStyle?> showMapStyleSheet(BuildContext, MapStyle selected)`, provider `routeMapSourceProvider` (TileSource? — null when online maps are off).

### Task 2: `ReplayTimeline`

**Files:** Create `lib/domain/engines/replay_timeline.dart`; Test `test/engines/replay_timeline_test.dart`.

**Produces:** `class ReplayFrame { int index; double lat; double lon; double meters; Duration moving; double get paceSecondsPerKm; }`, `class ReplayTimeline { ReplayTimeline(List<TrackPoint>); bool get isEmpty; double get totalMeters; Duration get totalMoving; ReplayFrame at(double progress); }`.

Tests: start and end frames; midpoint interpolates position and distance; a pause (moving time flat) is skipped; zero moving time falls back to distance; pace is moving ÷ distance.

### Task 3: Replay on the activity map

**Files:** Modify `route_map_view.dart` (done/remaining polylines + marker when `replayProgress` is set), `activity_detail_screen.dart` (`_MapHeader` stateful: `replay-play`, `replay-hud`, `replay-toggle`, `replay-scrub`, `replay-speed`, `replay-close`); Test `test/widget/replay_test.dart`.

Tests: play shows the HUD and hides the badges; after the full duration the HUD shows the full distance; scrubbing to the middle shows about half; speed toggles 1×→2×; close restores the badges; RouteMapView with progress draws a marker and two route passes.
