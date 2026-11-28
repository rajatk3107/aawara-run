# Phase 18 — Routes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:**
- Draw routes on the map, snapped to footpaths and roads or as straight lines.
- Save any activity as a route.
- Keep routes in a list under Maps and share them as GPX.
- Follow a route while recording, with distance to go and voice alerts when you leave it and when you're back.

**Architecture:**
- **Pure engines:** route geometry (length, nearest point, elevation gain) and a `RouteFollower` fed by live fixes, which emits off-route, back-on-route and finished events.
- **Data:** a `RoadRouter` (OSRM foot router at routing.openstreetmap.de) and an `ElevationService` (Open-Meteo). Both take an `http.Client` and return null on any failure.
- **Storage:** schema v9 adds a `routes` table, read and written by a `RouteRepository`.
- **Builder:** a `RouteDraft` controller keeps waypoints and one leg per pair, snapped or straight.
- **Recording:** `RunController.followRoute` hooks the follower into each accepted fix. The run screen draws the route and a banner.

**Tech Stack:** Dart, Riverpod, Drift v9, flutter_map 7, http (+ `http/testing.dart` MockClient).

**Spec:** `docs/superpowers/specs/2026-11-28-round3-roadmap.md` (Phase 18).

## Global Constraints

- **Snapping:**
  - URL: `GET https://routing.openstreetmap.de/routed-foot/route/v1/foot/{lon1},{lat1};{lon2},{lat2}?overview=full&geometries=geojson`.
  - Read `routes[0].geometry.coordinates` as `[lon, lat]` pairs.
  - Timeout 10 s, header `User-Agent: AawaraRun/1.0 (com.aawara.aawara_run)`.
  - Any failure (offline, timeout, non-200, `code != "Ok"`, empty geometry) means null, and that leg is drawn straight.
- **Elevation:**
  - URL: `GET https://api.open-meteo.com/v1/elevation?latitude=a,b,…&longitude=c,d,…`, which returns `{"elevation":[…]}`.
  - At most 100 coordinates per request.
  - The route is sampled every `max(25 m, length / 99)`, so one request covers most routes.
  - Gain is the sum of positive steps between samples.
  - A failure leaves elevation unknown (shown as "—"), never zero.
- **Following:**
  - Off route: more than **40 m** from every part of the route for **10 s** (by fix timestamps).
  - Back on route: within **30 m** (my call: the gap stops a runner at about 40 m from flapping).
  - No off-route alerts until you've first come within 40 m of the route, so walking to the start is quiet.
  - Progress along the route only moves forward. It searches from 50 m behind to 50 m + 15 m per second since the last fix ahead of the last progress, and falls back to the nearest point anywhere when nothing in that window is within 40 m. This keeps out-and-back routes right even with drift toward the other leg.
  - Finished: progress at least route length − 30 m while within 40 m of the end. This fires once.
  - Paused: no alerts and no progress.
  - Cues: "Off route", "Back on route", "Route complete".
- **Schema v9:** `routes` (id text PK, name text, distance_meters real, elevation_gain real nullable, points_json text `[[lat,lon],…]`, elevations_json text nullable, source_activity_id text nullable, created_at datetime).
- **Saved routes** are thinned to a point every ≥ 10 m (`SegmentMatcher.thin`). Routes from an activity use the activity's own altitudes and elevation gain.
- **GPX** for routes is a `<trk>` with `<ele>` when known and no times, UTF-8 encoded.
- **No internet:** the builder still works (straight lines, no elevation). A route can be followed offline.

## Review Focus

- Out-and-back and loop routes: progress must not jump to the return leg on the way out.
- GPS drift of about 20 m on the route never alerts, and one bad fix far off doesn't alert (it needs 10 s).
- Finishing the run while off route, or before the end, saves normally and says nothing extra.
- Deleting a route that is being followed doesn't break the run (the run keeps its own copy).
- Backup restore carries the routes table (tables are copied generically).

---

### Task 1: Route engines

**Files:** Create `lib/domain/engines/route_follower.dart`, `lib/domain/engines/route_geometry.dart`; Tests `test/engines/route_follower_test.dart`, `test/engines/route_geometry_test.dart`.

**Produces:**
- `RouteGeometry.length(List<RoutePoint>) → double`
- `RouteGeometry.sample(List<RoutePoint>, double every) → List<RoutePoint>` (keeps first and last)
- `RouteGeometry.gain(List<double>) → double`
- `RouteGeometry.nearest(List<RoutePoint>, RoutePoint) → (double meters, double along)`, plus `RouteLine` (projected polyline with `nearest(lat, lon, {from, to})` by metres along)
- `sealed class RouteEvent`, with `OffRoute`, `BackOnRoute` and `RouteFinished`.
- `class RouteFollower`:
  - Constructor: `RouteFollower(List<RoutePoint>)`.
  - `update(double lat, double lon, DateTime at) → List<RouteEvent>`.
  - Getters: `double progress`, `double remaining`, `double offBy`, `bool started`, `bool offRoute`, `bool finished`, `double length`.

**Tests:**
- length of a straight 1 km line is within 1 m;
- sample keeps the ends with the right spacing;
- gain sums only climbs;
- a run along the route never alerts, and remaining counts down;
- 20 m drift doesn't alert;
- a 100 m detour of 20 s gives one OffRoute after 10 s, then BackOnRoute when back within 30 m;
- one far-off fix doesn't alert;
- starting 200 m away is quiet until you reach the route;
- out-and-back progress grows monotonically past the turn;
- finishing fires RouteFinished once.

### Task 2: Road snapping and elevation

**Files:** Create `lib/data/routing/road_router.dart` (`RoadRouter`, `OsrmRouter`), `lib/data/routing/elevation_service.dart` (`ElevationService`, `OpenMeteoElevation`); providers `roadRouterProvider` and `elevationServiceProvider`; Tests `test/integration/road_router_test.dart`, `test/integration/elevation_service_test.dart`.

**Produces:**
- `abstract class RoadRouter { Future<List<RoutePoint>?> route(RoutePoint from, RoutePoint to); }`
- `OsrmRouter(http.Client, {String base})`
- `abstract class ElevationService { Future<List<double>?> elevations(List<RoutePoint>); }`
- `OpenMeteoElevation(http.Client)`, which batches by 100.

**Tests (MockClient):**
- the request URL has lon,lat order, the foot profile and the User-Agent;
- geometry parses to (lat, lon);
- `code: NoRoute`, a 500, malformed JSON or a thrown error each give null;
- elevation joins two batches for 150 points in order;
- a failure gives null.

### Task 3: Schema v9, `RouteRepository`, GPX

**Files:**
- Modify `tables.dart`/`app_database.dart` (v9).
- Create `lib/domain/models/saved_route.dart`, `lib/data/repositories/route_repository.dart`.
- Modify `gpx_exporter.dart` (`exportRoute`).
- Add `routeRepositoryProvider` and `routesProvider` (FutureProvider, invalidated on change).
- Tests: `test/integration/route_repository_test.dart`, `migration_test.dart`, `test/data/gpx_route_test.dart`.

**Produces:**
- `class SavedRoute { String id; String name; double meters; double? gain; List<RoutePoint> points; List<double>? elevations; String? sourceActivityId; DateTime createdAt; }`
- `RouteRepository`:
  - `create(name, points, {elevations, sourceActivityId}) → SavedRoute`, which thins and measures;
  - `fromActivity(activityId, name) → SavedRoute`;
  - `all()` (newest first), `byId`, `rename`, `delete`.
- `GpxExporter.exportRoute(name, points, elevations) → String`

**Tests:**
- create thins and measures;
- fromActivity keeps the track shape and the activity's gain;
- all is newest first;
- rename and delete work;
- deleting the source activity keeps the route;
- the v8→v9 migration;
- the route GPX has trkpts with ele and a non-ASCII name survives UTF-8.

### Task 4: Route builder

**Files:**
- Create `lib/application/route_draft.dart` (`RouteDraft` ChangeNotifier) and `lib/presentation/screens/route_builder_screen.dart`.
- Tests: `test/application/route_draft_test.dart`, `test/widget/route_builder_test.dart`.

**Produces:**
- `RouteDraft(RoadRouter, ElevationService)`:
  - fields: `bool snap` (default true), `List<RoutePoint> waypoints`, `List<RoutePoint> points`, `double meters`, `double? gain`, `bool fellBack`, `bool busy`;
  - methods: `add(RoutePoint)`, `undo()`, `clear()`, `refreshElevation()`.
- Snap applies to legs added from then on.

**UI keys:**
- `builder-map` (tap to add);
- `builder-snap` (switch, "Follow roads");
- `builder-undo`, `builder-clear`;
- `builder-distance`, `builder-gain`;
- `builder-save`, which opens a name dialog with `route-name` and `route-name-save`.

The map starts at the most recent activity's start, else zoom 3 over the world.

**Tests:**
- with a fake router, three taps give two snapped legs and the right distance;
- a failing router draws straight and shows "No connection — drawing straight lines" once;
- turning snap off draws straight;
- undo removes the last leg;
- elevation shows gain, or "—" on failure;
- save stores the route and pops.

### Task 5: Routes list, route page, save from activity

**Files:**
- Create `lib/presentation/screens/routes_screen.dart` (list and the route page).
- Modify `heatmap_screen.dart` (header button `maps-routes`) and `activity_detail_screen.dart` (header button `route-save` for activities with a track: name dialog, then "Saved to your routes").
- Change `share_activity_screen.dart` `_sendGpx` to UTF-8 (the same encoding as routes).
- Test: `test/widget/routes_ui_test.dart`.

**UI keys:**
- list: `route-new` and `route-<id>` tiles (name, distance, gain, a small map);
- route page: map, distance, gain, `route-share` (GPX via the share sheet), `route-rename`, `route-delete` and `route-delete-confirm`, `route-run`.
- `route-run` sets `pendingRouteProvider` and switches to the Record tab.

**Tests:**
- the Maps header opens the list;
- an empty list invites you to draw one;
- save from an activity puts it in the list;
- the route page shows distance;
- rename and delete work;
- share writes a GPX (fake share service);
- Run this route selects the Record tab with the route chosen.

### Task 6: Follow a route while recording

**Files:**
- Modify `run_controller.dart`:
  - `followRoute(SavedRoute)`;
  - `LiveStats.route` (`RouteStatus { name, remaining, offRoute, offBy, started, finished, points }`);
  - feed the follower on each accepted fix, skipped while paused;
  - speak the cues.
- Modify `run_screen.dart` (pre-start `route-chip` with a picker sheet, `route-banner`; the live map draws the route as a guide).
- Modify `route_map_view.dart` and `route_map.dart` (an optional `guide: List<RoutePoint>?` drawn under the track, and included in the fit).
- Tests: `test/integration/route_follow_test.dart`, `test/widget/route_follow_ui_test.dart`.

**Tests:**
- a scripted run along a route speaks no alerts and remaining reaches about 0 with "Route complete";
- a detour speaks "Off route" then "Back on route";
- paused fixes are ignored;
- the chip picks a route and the banner shows the distance to go;
- the pending route from the route page is preselected;
- finishing mid-route saves normally.
