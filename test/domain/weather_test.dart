import 'package:aawara_run/domain/models/weather.dart';
import 'package:aawara_run/presentation/widgets/weather_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('WMO codes read as plain words', () {
    expect(weatherLabel(0), 'Clear');
    expect(weatherLabel(2), 'Partly cloudy');
    expect(weatherLabel(3), 'Cloudy');
    expect(weatherLabel(45), 'Fog');
    expect(weatherLabel(53), 'Drizzle');
    expect(weatherLabel(63), 'Rain');
    expect(weatherLabel(73), 'Snow');
    expect(weatherLabel(81), 'Showers');
    expect(weatherLabel(86), 'Snow showers');
    expect(weatherLabel(95), 'Thunderstorm');
    expect(weatherLabel(42), '—');
  });

  test('each kind has its own icon', () {
    expect(weatherIcon(0), Icons.wb_sunny_outlined);
    expect(weatherIcon(63), isNot(weatherIcon(0)));
    expect(weatherIcon(95), isNot(weatherIcon(63)));
  });

  test('summary in metric and imperial', () {
    const w = Weather(
      temperature: 24.4,
      feelsLike: 26.2,
      humidity: 60,
      windKmh: 12.3,
      code: 0,
    );
    expect(w.summary(), '24° · feels 26° · Clear · 60% · 12 km/h');
    expect(w.summary(useMiles: true), '76° · feels 79° · Clear · 60% · 8 mph');
    expect(w.short(), '24° · Clear');
  });
}
