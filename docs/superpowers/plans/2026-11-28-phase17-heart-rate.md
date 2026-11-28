# Phase 17 — Heart rate & Health Connect Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:**
- Live heart rate from any standard Bluetooth sensor (Rajat's WHOOP 5.0 with "Broadcast heart rate" on).
- Heart rate kept on every point, including imported files.
- Zones, an effort score, and charts.
- Runs sent to Health Connect, and watch heart rate filled in from it.

**Architecture:**
- **Pure engines:** the BLE Heart Rate Measurement parser, heart-rate zones, TRIMP.
- **Schema v8:** `gps_points.heart_rate`, `activities.avg_heart_rate`, `activities.max_heart_rate`.
- **Bluetooth:** a `HeartRateSensor` interface (flutter_blue_plus implementation) feeds the run controller, which tags each point with the latest bpm.
- **Health Connect:** a `HealthSync` interface (`health` package) writes saved runs and reads heart-rate samples.

**Tech Stack:** flutter_blue_plus 2.3.15, health 13.1.4, Drift v8.

**Spec:** `docs/superpowers/specs/2026-11-28-round3-roadmap.md` (Phase 17).

## Global Constraints

- **Zones** (share of max heart rate):
  - Z1 50–60%, Z2 60–70%, Z3 70–80%, Z4 80–90%, Z5 90%+.
  - Below 50% isn't zoned.
- **Max and resting heart rate:** set in Settings › Heart rate. Defaults:
  - max = the highest heart rate seen in your activities, if above 150, else 190;
  - rest = 60.
- **Effort score (Banister TRIMP):**
  - `Σ minutes · HRr · 0.64 · e^(1.92 · HRr)`, where `HRr = (HR − rest) / (max − rest)` clamped to 0–1.
  - Only moving time counts.
- **Live heart rate:** a bpm older than 5 s is treated as no signal (null).
- **Permissions:** Bluetooth scan/connect and Health Connect read/write are requested by the app; Rajat grants them, never us.
- **Device-only checks** (real BLE, Health Connect) wait for the phone; everything else is tested with fakes.

## Review Focus

- Activities without heart rate show no heart-rate sections (not zeros).
- A sensor that drops mid-run leaves gaps (null), not stale values.
- Imported FIT heart rate is stored and drives zones and the effort score like recorded heart rate.
- Writing to Health Connect is off by default and never blocks saving.
- The migration keeps existing points.

---

### Task 1: Heart-rate engines

**Files:** Create `lib/domain/engines/heart_rate.dart`; Test `test/engines/heart_rate_test.dart`.

**Produces:**
- `int? parseHeartRateMeasurement(List<int> bytes)`
- `HeartZones.bounds(int max) → List<(int, int)>`
- `HeartZones.timeIn(List<TrackPoint>, List<int?> hr, int max) → List<Duration>` (5)
- `trimp(List<TrackPoint>, List<int?> hr, {required int max, required int rest}) → double`
- `HeartStats.of(List<int?>) → (int avg, int max)?`

### Task 2: Schema v8, import storage and activity display

**Files:**
- Modify `tables.dart`/`app_database.dart` (v8), `activity_repository.dart` (`heartRatesFor(id)`, save heart rate with points, avg/max), `import_service.dart` (store heart rate), `settings_repository.dart`/`run_controller.dart` (`maxHeartRate`, `restingHeartRate`), `settings_screen.dart` (Heart rate section), `activity_detail_screen.dart` (avg/max heart rate stats, heart-rate chart, zones `hr-zones`, effort `hr-effort`).
- Tests: `test/integration/heart_rate_storage_test.dart`, `migration_test.dart`, `test/widget/heart_rate_ui_test.dart`.

### Task 3: Live heart rate from a Bluetooth sensor

**Files:**
- Create `lib/data/device/heart_rate_sensor.dart` (interface + flutter_blue_plus implementation), `lib/presentation/screens/sensor_screen.dart`.
- Modify `run_controller.dart` (connect on start, `LiveStats.heartRate`, tag points), `run_screen.dart` (live bpm tile), `AndroidManifest.xml` (BLUETOOTH_SCAN/CONNECT), `settings_screen.dart` (Sensors row).
- Tests: `test/integration/live_heart_rate_test.dart`, `test/widget/sensor_screen_test.dart`.

### Task 4: Health Connect

**Files:**
- Create `lib/data/device/health_sync.dart` (interface + `health` implementation).
- Modify the manifest (Health Connect permissions, rationale intent), `settings_screen.dart` (Health Connect toggles), `run_controller`/`import`/`save` (write after save when on), `activity_detail_screen.dart` (a "Get heart rate from Health Connect" action for activities without heart rate).
- Test: `test/integration/health_sync_test.dart` (fake client: write mapping, fill heart rate by time window).
