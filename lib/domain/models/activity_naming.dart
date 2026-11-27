import 'sport.dart';

/// Automatic activity title, e.g. "Morning Run" or "Evening Ride", used
/// when the user leaves the title blank.
String defaultActivityName(SportType sport, DateTime at) {
  final h = at.hour;
  final part = h < 11
      ? 'Morning'
      : h < 15
          ? 'Midday'
          : h < 19
              ? 'Afternoon'
              : h < 22
                  ? 'Evening'
                  : 'Night';
  return '$part ${sport.label}';
}
