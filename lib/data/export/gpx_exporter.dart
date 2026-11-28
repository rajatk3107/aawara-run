import 'dart:convert';
import 'dart:typed_data';

import 'package:xml/xml.dart';

import '../../domain/engines/route_privacy.dart';
import '../../domain/models/gps_point.dart';

/// GPX 1.1 serialisation for activity export and import.
class GpxExporter {
  const GpxExporter();

  /// Builds a GPX document for a single activity.
  String export({
    required String name,
    required DateTime startedAt,
    required List<TrackPoint> track,
  }) {
    final builder = XmlBuilder();
    builder.processing('xml', 'version="1.0" encoding="UTF-8"');
    builder.element(
      'gpx',
      attributes: {
        'version': '1.1',
        'creator': 'Aawara Run',
        'xmlns': 'http://www.topografix.com/GPX/1/1',
        'xmlns:xsi': 'http://www.w3.org/2001/XMLSchema-instance',
        'xsi:schemaLocation':
            'http://www.topografix.com/GPX/1/1 '
            'http://www.topografix.com/GPX/1/1/gpx.xsd',
      },
      nest: () {
        builder.element(
          'metadata',
          nest: () {
            builder.element('name', nest: name);
            builder.element('time', nest: startedAt.toUtc().toIso8601String());
          },
        );
        builder.element(
          'trk',
          nest: () {
            builder.element('name', nest: name);
            builder.element('type', nest: 'running');
            builder.element(
              'trkseg',
              nest: () {
                for (final p in track) {
                  builder.element(
                    'trkpt',
                    attributes: {
                      'lat': p.lat.toStringAsFixed(7),
                      'lon': p.lon.toStringAsFixed(7),
                    },
                    nest: () {
                      if (p.point.altitude != null) {
                        builder.element(
                          'ele',
                          nest: p.point.altitude!.toStringAsFixed(2),
                        );
                      }
                      builder.element(
                        'time',
                        nest: p.timestamp.toUtc().toIso8601String(),
                      );
                      if (p.accuracy != null) {
                        builder.element(
                          'hdop',
                          nest: (p.accuracy! / 5).toStringAsFixed(2),
                        );
                      }
                    },
                  );
                }
              },
            );
          },
        );
      },
    );

    return builder.buildDocument().toXmlString(pretty: true, indent: '  ');
  }

  /// GPX bytes for writing to a file (UTF-8, so any name survives).
  static Uint8List encode(String gpx) => Uint8List.fromList(utf8.encode(gpx));

  /// A saved route as a GPX track: points, heights when known, no times.
  String exportRoute({
    required String name,
    required List<RoutePoint> points,
    List<double>? elevations,
  }) {
    final heights = elevations != null && elevations.length == points.length
        ? elevations
        : null;
    final builder = XmlBuilder();
    builder.processing('xml', 'version="1.0" encoding="UTF-8"');
    builder.element(
      'gpx',
      attributes: {
        'version': '1.1',
        'creator': 'Aawara Run',
        'xmlns': 'http://www.topografix.com/GPX/1/1',
      },
      nest: () {
        builder.element(
          'metadata',
          nest: () => builder.element('name', nest: name),
        );
        builder.element(
          'trk',
          nest: () {
            builder.element('name', nest: name);
            builder.element(
              'trkseg',
              nest: () {
                for (final (i, (lat, lon)) in points.indexed) {
                  builder.element(
                    'trkpt',
                    attributes: {
                      'lat': lat.toStringAsFixed(7),
                      'lon': lon.toStringAsFixed(7),
                    },
                    nest: () {
                      if (heights != null) {
                        builder.element(
                          'ele',
                          nest: heights[i].toStringAsFixed(1),
                        );
                      }
                    },
                  );
                }
              },
            );
          },
        );
      },
    );
    return builder.buildDocument().toXmlString(pretty: true, indent: '  ');
  }

  /// Parses a GPX document back into raw GPS points.
  List<GpsPoint> parse(String xmlString) {
    final doc = XmlDocument.parse(xmlString);
    final points = <GpsPoint>[];
    for (final trkpt in doc.findAllElements('trkpt')) {
      final lat = double.tryParse(trkpt.getAttribute('lat') ?? '');
      final lon = double.tryParse(trkpt.getAttribute('lon') ?? '');
      if (lat == null || lon == null) continue;

      final ele = trkpt.getElement('ele')?.innerText;
      final time = trkpt.getElement('time')?.innerText;

      points.add(
        GpsPoint(
          lat: lat,
          lon: lon,
          timestamp: time != null
              ? DateTime.tryParse(time) ?? DateTime.now()
              : DateTime.now(),
          altitude: ele != null ? double.tryParse(ele) : null,
        ),
      );
    }
    return points;
  }
}
