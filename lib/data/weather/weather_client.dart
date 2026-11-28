import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/models/weather.dart';

/// Looks up the weather at a place and time.
abstract class WeatherClient {
  /// Conditions at [start] near ([lat], [lon]), or null when unknown
  /// (offline, no data yet, server trouble).
  Future<Weather?> at(double lat, double lon, DateTime start);
}

/// Open-Meteo (no key): the forecast API for the last few days, the
/// archive for anything older.
class OpenMeteoWeather implements WeatherClient {
  OpenMeteoWeather(this._client, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final http.Client _client;
  final DateTime Function() _now;

  static const recent = Duration(days: 5);
  static const timeout = Duration(seconds: 10);
  static const _fields =
      'temperature_2m,apparent_temperature,relative_humidity_2m,'
      'wind_speed_10m,weather_code';

  @override
  Future<Weather?> at(double lat, double lon, DateTime start) async {
    final utc = start.toUtc();
    final day =
        '${utc.year.toString().padLeft(4, '0')}-'
        '${utc.month.toString().padLeft(2, '0')}-'
        '${utc.day.toString().padLeft(2, '0')}';
    final archive = _now().toUtc().difference(utc) > recent;
    final url = Uri.https(
      archive ? 'archive-api.open-meteo.com' : 'api.open-meteo.com',
      archive ? '/v1/archive' : '/v1/forecast',
      {
        'latitude': lat.toStringAsFixed(4),
        'longitude': lon.toStringAsFixed(4),
        'hourly': _fields,
        'start_date': day,
        'end_date': day,
        'timezone': 'GMT',
      },
    );
    try {
      final r = await _client.get(url).timeout(timeout);
      if (r.statusCode != 200) return null;
      final body = jsonDecode(r.body);
      final hourly = body is Map ? body['hourly'] : null;
      if (hourly is! Map) return null;
      final times = hourly['time'];
      if (times is! List || times.isEmpty) return null;
      // The hour nearest the start.
      var best = 0;
      var bestGap = double.infinity;
      for (var i = 0; i < times.length; i++) {
        final t = DateTime.tryParse('${times[i]}Z');
        if (t == null) continue;
        final gap = t.difference(utc).inSeconds.abs().toDouble();
        if (gap < bestGap) {
          best = i;
          bestGap = gap;
        }
      }
      double? value(String key) {
        final list = hourly[key];
        if (list is! List || best >= list.length) return null;
        final v = list[best];
        return v is num ? v.toDouble() : null;
      }

      final temp = value('temperature_2m');
      final feels = value('apparent_temperature');
      final humidity = value('relative_humidity_2m');
      final wind = value('wind_speed_10m');
      final code = value('weather_code');
      if (temp == null ||
          feels == null ||
          humidity == null ||
          wind == null ||
          code == null) {
        return null;
      }
      return Weather(
        temperature: temp,
        feelsLike: feels,
        humidity: humidity,
        windKmh: wind,
        code: code.round(),
      );
    } catch (_) {
      return null;
    }
  }
}
