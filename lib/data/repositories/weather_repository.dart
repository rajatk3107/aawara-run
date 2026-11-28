import 'package:drift/drift.dart';

import '../../domain/models/weather.dart';
import '../database/app_database.dart';
import '../weather/weather_client.dart';

/// Weather at the start of activities, fetched once and kept.
class WeatherRepository {
  WeatherRepository(this._db, this._client, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final WeatherClient _client;
  final DateTime Function() _now;

  /// How far back the start-up sweep looks for activities without weather.
  static const sweepWindow = Duration(days: 30);

  Future<Weather?> get(String activityId) async {
    final row = await (_db.select(
      _db.activityWeather,
    )..where((w) => w.activityId.equals(activityId))).getSingleOrNull();
    return row == null
        ? null
        : Weather(
            temperature: row.temperature,
            feelsLike: row.feelsLike,
            humidity: row.humidity,
            windKmh: row.windKmh,
            code: row.code,
          );
  }

  /// Looks up and keeps the weather at the activity's first GPS point.
  /// Null when it has no track or the lookup fails (try again later).
  Future<Weather?> fill(String activityId) async {
    final known = await get(activityId);
    if (known != null) return known;
    final first =
        await (_db.select(_db.gpsPoints)
              ..where((p) => p.activityId.equals(activityId))
              ..orderBy([(p) => OrderingTerm.asc(p.sequence)])
              ..limit(1))
            .getSingleOrNull();
    if (first == null) return null;
    final activity = await (_db.select(
      _db.activities,
    )..where((a) => a.id.equals(activityId))).getSingleOrNull();
    if (activity == null) return null;
    final w = await _client.at(first.lat, first.lon, activity.startedAt);
    if (w == null) return null;
    await _db
        .into(_db.activityWeather)
        .insertOnConflictUpdate(
          ActivityWeatherCompanion.insert(
            activityId: activityId,
            temperature: w.temperature,
            feelsLike: w.feelsLike,
            humidity: w.humidity,
            windKmh: w.windKmh,
            code: w.code,
            fetchedAt: _now(),
          ),
        );
    return w;
  }

  /// Fills weather for recent activities that have a track but no weather
  /// yet (newest first). Returns how many were filled.
  Future<int> sweep({int limit = 20}) async {
    final since = _now().subtract(sweepWindow);
    final rows = await _db
        .customSelect(
          'SELECT a.id FROM activities a '
          'WHERE a.started_at >= ? '
          'AND EXISTS (SELECT 1 FROM gps_points g WHERE g.activity_id = a.id) '
          'AND NOT EXISTS (SELECT 1 FROM activity_weather w '
          ' WHERE w.activity_id = a.id) '
          'ORDER BY a.started_at DESC LIMIT ?',
          variables: [Variable.withDateTime(since), Variable.withInt(limit)],
          readsFrom: {_db.activities, _db.gpsPoints, _db.activityWeather},
        )
        .get();
    var filled = 0;
    for (final r in rows) {
      if (await fill(r.read<String>('id')) != null) filled++;
    }
    return filled;
  }
}
