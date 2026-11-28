import 'package:xml/xml.dart';

import '../../domain/models/gps_point.dart';
import 'imported_activity.dart';
import 'sport_names.dart';

/// Reads a recorded track from GPX 1.0/1.1. Segments are joined; heart
/// rate comes from Garmin's TrackPointExtension. A route with no times is
/// refused (it isn't an activity).
ImportedActivity readGpx(String text) {
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(text);
  } on XmlException {
    throw const ImportFormatException("That file isn't a GPX file");
  }
  final points = <GpsPoint>[];
  final heart = <int?>[];
  for (final pt in doc.findAllElements('trkpt', namespace: '*')) {
    final lat = double.tryParse(pt.getAttribute('lat') ?? '');
    final lon = double.tryParse(pt.getAttribute('lon') ?? '');
    final time = DateTime.tryParse(_child(pt, 'time') ?? '');
    if (lat == null || lon == null || time == null) continue;
    points.add(
      GpsPoint(
        lat: lat,
        lon: lon,
        timestamp: time.toUtc(),
        altitude: double.tryParse(_child(pt, 'ele') ?? ''),
      ),
    );
    final hr = pt.descendants
        .whereType<XmlElement>()
        .where((e) => e.localName == 'hr')
        .firstOrNull;
    heart.add(int.tryParse(hr?.innerText.trim() ?? ''));
  }
  if (points.isEmpty) {
    throw const ImportFormatException(
      'This GPX has no timed track points (it may be a route)',
    );
  }
  final trk = doc.findAllElements('trk', namespace: '*').firstOrNull;
  final name = trk == null ? null : _child(trk, 'name');
  return ImportedActivity(
    name: name == null || name.isEmpty ? null : name,
    sport: sportFromName(trk == null ? null : _child(trk, 'type')),
    startedAt: points.first.timestamp,
    points: points,
    heartRate: heart,
    description: trk == null ? null : _child(trk, 'desc'),
  );
}

String? _child(XmlElement e, String name) => e.childElements
    .where((c) => c.localName == name)
    .firstOrNull
    ?.innerText
    .trim();
