# Phase 19 — Small touches Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:**

- **Weather:** the conditions at the start of each run, on the activity page and optionally on share cards.
- **Weekly summary:** a Monday-morning notification with last week's totals. Off by default.
- **Year in review:** a screen and share cards for the year.

**Architecture:**

- **Weather:** a pure WMO-code mapper and an `OpenMeteoWeather` client (forecast API for recent runs, archive API for older ones). Schema v10 adds an `activity_weather` table. A `WeatherRepository` fills it after save and sweeps recent misses on app start.
- **Weekly summary:** a pure `WeeklySummary` engine. A `WeeklyNotifier` interface (flutter_local_notifications implementation) reschedules a single notification for the next Monday 08:00 whenever the data or the setting changes. The text is computed at scheduling time, so it stays right without background work.
- **Year in review:** a pure `YearInReview` engine over facts, PR history, trophies and start points; a screen; share cards via the existing `sendCard`.

**Tech Stack:** Dart, Riverpod, Drift v10, http, flutter_local_notifications 18 + timezone.

**Spec:** `docs/superpowers/specs/2026-11-28-round3-roadmap.md` (Phase 19).

## Global Constraints

- **Weather requests:**
  - A run started within the last 5 days uses `https://api.open-meteo.com/v1/forecast`. Older runs use `https://archive-api.open-meteo.com/v1/archive`.
  - Query: `latitude`, `longitude` (start point, 4 decimals), `hourly=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code`, `start_date`=`end_date`= the UTC date of the start, `timezone=GMT`.
  - Take the hour nearest the start. Timeout 10 s.
  - Any failure, or a null value for that hour, means no weather (retried later).
- **When weather is fetched:**
  - After saving a recorded run (unawaited; never blocks saving).
  - On app start, for up to 20 activities with a GPS track, started in the last 30 days and without weather, newest first (my call: imported history isn't backfilled).
- **WMO codes:**
  - 0 Clear; 1–2 Partly cloudy; 3 Cloudy; 45/48 Fog; 51–57 Drizzle; 61–67 Rain; 71–77 Snow; 80–82 Showers; 85–86 Snow showers; 95–99 Thunderstorm; anything else "—".
  - Each gets an icon.
- **Units:** °C and km/h; miles mode shows °F and mph.
- **Schema v10:** `activity_weather` (activity_id text PK → activities ON DELETE CASCADE, temperature real, feels_like real, humidity real, wind_kmh real, code int, fetched_at datetime).
- **Weekly summary:**
  - Weeks run Monday to Sunday. The notification fires Monday 08:00 local, with id 7001, scheduled `inexactAllowWhileIdle`.
  - It's rescheduled on app start, after saving, importing or deleting an activity, and when the setting is turned on.
  - Text: "Last week: 4 runs, 23.5 km, +12% vs the week before". It says "activities" when the week isn't all run-family. The comparison is left out when the week before is empty.
  - Last week empty but the week before not: "No activities last week (12.0 km the week before). Time for a run?". Both empty: nothing scheduled.
  - Setting `weekly_summary` is off by default. Turning it on asks for notification permission (Rajat grants). A refusal leaves it off with a message.
- **Year in review:**
  - Calendar year. What it shows:
    - activities, distance, moving time, climb and active days;
    - the best month by distance;
    - the longest activity;
    - PRs set that year (count and up to 3);
    - trophies earned that year;
    - top places: the 3 most-used start areas (start points on a 1 km grid), each with a count and its latest activity's track.
  - A Progress card appears from 1 Dec (this year) to 31 Jan (last year). Statistics links to any year with activities.

## Review Focus

- A run with no GPS track gets no weather request and shows no weather row.
- The weekly summary uses local week boundaries: a Sunday 23:30 run counts in that week.
- Rescheduling never stacks notifications (one id).
- Year in review for a year with no activities says so instead of zeros.
- Deleting an activity removes its weather (cascade), and backup restore carries the table.

---

### Task 1: Weather engine and client

**Files:** Create `lib/domain/models/weather.dart` (`Weather` with `summary`/`short`, `weatherLabel`), `lib/presentation/widgets/weather_icon.dart` (`weatherIcon`), `lib/data/weather/weather_client.dart` (`WeatherClient` interface, `OpenMeteoWeather(http.Client, {DateTime Function() now})`); Tests `test/domain/weather_test.dart`, `test/integration/weather_client_test.dart`.

**Produces:**

- `class Weather { double temperature; double feelsLike; double humidity; double windKmh; int code; }`
- `weatherLabel(int)`, `weatherIcon(int)`
- `Future<Weather?> at(double lat, double lon, DateTime start)`

**Tests:**

- code mapping;
- forecast vs archive host by age;
- the query parameters;
- the nearest hour is picked;
- nulls, 500s, bad JSON and offline give null.

### Task 2: Weather storage, fill and display

**Files:**

- Modify `tables.dart`/`app_database.dart` (v10).
- Create `lib/data/repositories/weather_repository.dart` (`get`, `fill(activityId)`, `sweep({limit, now})`).
- Providers: `weatherClientProvider`, `weatherRepositoryProvider`, `activityWeatherProvider(id)`.
- Hooks: SaveActivityScreen after save (unawaited), app start sweep.
- Activity page row `activity-weather`.
- Tests: `test/integration/weather_repository_test.dart`, `migration_test.dart`, `test/widget/weather_ui_test.dart`.

**Tests:**

- fill stores from the start point;
- no track → no request;
- a failure stores nothing and a later sweep fills it;
- the sweep is limited and newest first, and skips old activities;
- cascade on delete;
- the activity page shows "24° · feels 26° · Clear · 60% · 12 km/h", or no row;
- the v9→v10 migration.

### Task 3: Weather on share cards

**Files:** Modify `share_data.dart` (`Weather? weather`), `share_data_loader.dart`, `share_card.dart` (a weather line when `showWeather`), `share_composition.dart`, `share_activity_screen.dart` (toggle `weather-toggle`, shown only when weather is known; default on); Test in `test/widget/share_activity_screen_test.dart`.

**Tests:**

- the toggle appears only with weather;
- the card shows the weather line;
- toggled off, it hides.

### Task 4: Weekly summary notification

**Files:**

- Create `lib/domain/engines/weekly_summary.dart` (`WeeklySummary.compute(facts, now) → (DateTime fireAt, String title, String body)?`).
- Create `lib/data/device/weekly_notifier.dart` (`WeeklyNotifier { requestPermission(); schedule(at, title, body); cancel(); }`, `LocalWeeklyNotifier`).
- Add `weeklySummaryReschedule(ref)`.
- Modify the settings repo/RunSettings (`weeklySummary`), `settings_screen.dart` (`setting-weekly`), the manifest (boot permission and the plugin's receivers), and pubspec (`timezone`).
- Tests: `test/engines/weekly_summary_test.dart`, `test/widget/weekly_summary_ui_test.dart`.

**Tests:**

- fire time on a Wednesday is next Monday 08:00;
- on Monday before 08:00 it's today, after 08:00 next week;
- the text with runs, with mixed sports and with no comparison;
- the empty-week message;
- both empty → null;
- a Sunday 23:30 activity counts in its week;
- the switch asks permission and schedules;
- a refusal stays off;
- turning it off cancels.

### Task 5: Year-in-review engine

**Files:** Create `lib/domain/engines/year_in_review.dart`; Test `test/engines/year_in_review_test.dart`.

**Produces:**

- `YearInReview.compute({required int year, required List<ActivityFacts> facts, required List<(DateTime, String label, int seconds)> prs, required List<(DateTime, String title)> trophies, required List<(String activityId, double lat, double lon, DateTime start)> starts}) → YearStats?`
- `YearStats` holds the totals, `bestMonth` (month, meters), `longest` (id, meters), `prs`, `trophies`, and `places` (`List<(double lat, double lon, int count, String latestActivityId)>`).

**Tests:**

- totals for the year only;
- the best month;
- the longest;
- PRs and trophies filtered to the year;
- start points grouped within 1 km of a place's centre, top 3 by count;
- an empty year → null.

### Task 6: Year-in-review screen and cards

**Files:**

- Create `lib/presentation/screens/year_review_screen.dart` and `lib/presentation/share/year_cards.dart`.
- Add `yearReviewProvider(year)`.
- Modify `progress_screen.dart` (`year-review-card` from 1 Dec to 31 Jan) and `statistics_screen.dart` (`year-review-<year>` links).
- Test `test/widget/year_review_test.dart`.

**Tests:**

- the card shows in December and January only (clock override);
- the screen shows totals, the best month, the longest and places;
- an empty year says so;
- the share buttons send a captured card (fake share service).
