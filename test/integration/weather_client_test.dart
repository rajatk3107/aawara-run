import 'dart:convert';

import 'package:aawara_run/data/weather/weather_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final now = DateTime.utc(2026, 11, 28, 12);

  String hourly({List<Object?>? temp}) => jsonEncode({
    'hourly': {
      'time': ['2026-11-20T06:00', '2026-11-20T07:00', '2026-11-20T08:00'],
      'temperature_2m': temp ?? [20.0, 21.5, 23.0],
      'apparent_temperature': [21.0, 22.5, 24.0],
      'relative_humidity_2m': [80, 75, 70],
      'wind_speed_10m': [5.0, 7.5, 9.0],
      'weather_code': [3, 2, 1],
    },
  });

  test('older runs use the archive and take the nearest hour', () async {
    late Uri seen;
    final c = OpenMeteoWeather(
      MockClient((r) async {
        seen = r.url;
        return http.Response(hourly(), 200);
      }),
      now: () => now,
    );
    final w = await c.at(12.97161, 77.59462, DateTime.utc(2026, 11, 20, 7, 20));
    expect(seen.host, 'archive-api.open-meteo.com');
    expect(seen.path, '/v1/archive');
    expect(seen.queryParameters['latitude'], '12.9716');
    expect(seen.queryParameters['longitude'], '77.5946');
    expect(seen.queryParameters['start_date'], '2026-11-20');
    expect(seen.queryParameters['end_date'], '2026-11-20');
    expect(seen.queryParameters['timezone'], 'GMT');
    expect(
      seen.queryParameters['hourly'],
      'temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code',
    );
    expect(w!.temperature, 21.5);
    expect(w.feelsLike, 22.5);
    expect(w.humidity, 75);
    expect(w.windKmh, 7.5);
    expect(w.code, 2);
  });

  test(
    'recent runs use the forecast, and the hour rounds up past :30',
    () async {
      late Uri seen;
      final c = OpenMeteoWeather(
        MockClient((r) async {
          seen = r.url;
          return http.Response(hourly(), 200);
        }),
        now: () => DateTime.utc(2026, 11, 22),
      );
      final w = await c.at(12.97, 77.59, DateTime.utc(2026, 11, 20, 7, 40));
      expect(seen.host, 'api.open-meteo.com');
      expect(seen.path, '/v1/forecast');
      expect(w!.temperature, 23.0);
    },
  );

  test('a local start time is matched by its UTC hour', () async {
    final c = OpenMeteoWeather(
      MockClient((_) async => http.Response(hourly(), 200)),
      now: () => now,
    );
    // 12:50 IST is 07:20 UTC.
    final ist = DateTime.utc(2026, 11, 20, 7, 20).toLocal();
    expect((await c.at(12.97, 77.59, ist))!.temperature, 21.5);
  });

  test('missing values, errors and no network give null', () async {
    Future<Object?> with_(MockClientHandler h) => OpenMeteoWeather(
      MockClient(h),
      now: () => now,
    ).at(12.97, 77.59, DateTime.utc(2026, 11, 20, 7));
    expect(
      await with_(
        (_) async => http.Response(hourly(temp: [20.0, null, 23.0]), 200),
      ),
      isNull,
    );
    expect(await with_((_) async => http.Response('', 500)), isNull);
    expect(await with_((_) async => http.Response('{bad', 200)), isNull);
    expect(
      await with_((_) async => throw http.ClientException('offline')),
      isNull,
    );
    expect(
      await with_((_) async => http.Response(jsonEncode({}), 200)),
      isNull,
    );
  });
}
