/// Conditions at the start of an activity.
class Weather {
  const Weather({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windKmh,
    required this.code,
  });

  /// °C.
  final double temperature;
  final double feelsLike;

  /// Relative humidity, %.
  final double humidity;
  final double windKmh;

  /// WMO weather code.
  final int code;

  static String _deg(double c, bool useMiles) =>
      '${(useMiles ? c * 9 / 5 + 32 : c).round()}°';

  /// "24° · feels 26° · Clear · 60% · 12 km/h".
  String summary({bool useMiles = false}) {
    final wind = useMiles
        ? '${(windKmh / 1.609344).round()} mph'
        : '${windKmh.round()} km/h';
    return '${_deg(temperature, useMiles)} · feels ${_deg(feelsLike, useMiles)}'
        ' · ${weatherLabel(code)} · ${humidity.round()}% · $wind';
  }

  /// "24° · Clear", for share cards.
  String short({bool useMiles = false}) =>
      '${_deg(temperature, useMiles)} · ${weatherLabel(code)}';
}

/// WMO weather code in plain words.
String weatherLabel(int code) => switch (code) {
  0 => 'Clear',
  1 || 2 => 'Partly cloudy',
  3 => 'Cloudy',
  45 || 48 => 'Fog',
  >= 51 && <= 57 => 'Drizzle',
  >= 61 && <= 67 => 'Rain',
  >= 71 && <= 77 => 'Snow',
  >= 80 && <= 82 => 'Showers',
  85 || 86 => 'Snow showers',
  >= 95 && <= 99 => 'Thunderstorm',
  _ => '—',
};
