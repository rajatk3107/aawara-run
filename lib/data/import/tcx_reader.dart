import 'package:xml/xml.dart';

import '../../domain/models/gps_point.dart';
import 'imported_activity.dart';
import 'sport_names.dart';

/// Reads the first activity of a Garmin TCX file. Trackpoints without a
/// position are skipped (indoor files keep only the lap totals).
ImportedActivity readTcx(String text) {
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(text);
  } on XmlException {
    throw const ImportFormatException("That file isn't a TCX file");
  }
  final activity = doc.findAllElements('Activity', namespace: '*').firstOrNull;
  if (activity == null) {
    throw const ImportFormatException('This TCX file has no activity');
  }
  final points = <GpsPoint>[];
  final heart = <int?>[];
  var distance = 0.0, seconds = 0.0;
  var calories = 0;
  var hasTotals = false;
  for (final lap in _all(activity, 'Lap')) {
    final lapDistance = double.tryParse(_text(lap, 'DistanceMeters') ?? '');
    final lapTime = double.tryParse(_text(lap, 'TotalTimeSeconds') ?? '');
    if (lapDistance != null) distance += lapDistance;
    if (lapTime != null) seconds += lapTime;
    calories += int.tryParse(_text(lap, 'Calories') ?? '') ?? 0;
    hasTotals |= lapDistance != null || lapTime != null;
    for (final tp in _all(lap, 'Trackpoint')) {
      final time = DateTime.tryParse(_text(tp, 'Time') ?? '');
      final pos = _all(tp, 'Position').firstOrNull;
      if (time == null || pos == null) continue;
      final lat = double.tryParse(_text(pos, 'LatitudeDegrees') ?? '');
      final lon = double.tryParse(_text(pos, 'LongitudeDegrees') ?? '');
      if (lat == null || lon == null) continue;
      points.add(
        GpsPoint(
          lat: lat,
          lon: lon,
          timestamp: time.toUtc(),
          altitude: double.tryParse(_text(tp, 'AltitudeMeters') ?? ''),
        ),
      );
      final hr = _all(tp, 'HeartRateBpm').firstOrNull;
      heart.add(hr == null ? null : int.tryParse(_text(hr, 'Value') ?? ''));
    }
  }
  final id = DateTime.tryParse(_text(activity, 'Id') ?? '')?.toUtc();
  return ImportedActivity(
    sport: sportFromName(activity.getAttribute('Sport')),
    startedAt: id ?? (points.isEmpty ? null : points.first.timestamp),
    points: points,
    heartRate: heart,
    distanceMeters: hasTotals ? distance : null,
    moving: hasTotals ? Duration(milliseconds: (seconds * 1000).round()) : null,
    calories: calories > 0 ? calories : null,
    description: _text(activity, 'Notes'),
  );
}

Iterable<XmlElement> _all(XmlElement e, String name) =>
    e.descendants.whereType<XmlElement>().where((c) => c.localName == name);

String? _text(XmlElement e, String name) => e.childElements
    .where((c) => c.localName == name)
    .firstOrNull
    ?.innerText
    .trim();
