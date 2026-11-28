import 'package:aawara_run/data/import/gpx_reader.dart';
import 'package:aawara_run/data/import/imported_activity.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

const _gpx = '''<?xml version="1.0" encoding="UTF-8"?>
<gpx creator="StravaGPX Android" version="1.1"
  xmlns="http://www.topografix.com/GPX/1/1"
  xmlns:gpxtpx="http://www.garmin.com/xmlschemas/TrackPointExtension/v1">
 <metadata><time>2026-11-12T01:45:03Z</time></metadata>
 <trk>
  <name>Thursday Morning Run</name>
  <type>running</type>
  <trkseg>
   <trkpt lat="12.9716" lon="77.5946"><ele>920.4</ele><time>2026-11-12T01:45:03Z</time>
    <extensions><gpxtpx:TrackPointExtension><gpxtpx:hr>132</gpxtpx:hr></gpxtpx:TrackPointExtension></extensions></trkpt>
   <trkpt lat="12.9720" lon="77.5946"><ele>921.0</ele><time>2026-11-12T01:45:13Z</time></trkpt>
  </trkseg>
  <trkseg>
   <trkpt lat="12.9730" lon="77.5946"><time>2026-11-12T01:46:13Z</time>
    <extensions><gpxtpx:TrackPointExtension><gpxtpx:hr>140</gpxtpx:hr></gpxtpx:TrackPointExtension></extensions></trkpt>
  </trkseg>
 </trk>
</gpx>''';

void main() {
  test('reads name, sport, points, altitude and heart rate', () {
    final a = readGpx(_gpx);
    expect(a.name, 'Thursday Morning Run');
    expect(a.sport, SportType.run);
    expect(a.startedAt, DateTime.utc(2026, 11, 12, 1, 45, 3));
    expect(a.points, hasLength(3));
    expect(a.points.first.lat, 12.9716);
    expect(a.points.first.lon, 77.5946);
    expect(a.points.first.altitude, 920.4);
    expect(a.points.last.altitude, isNull);
    expect(a.points[1].timestamp, DateTime.utc(2026, 11, 12, 1, 45, 13));
    expect(a.heartRate, [132, null, 140]);
  });

  test('a numeric Strava type and a missing name are fine', () {
    final a = readGpx(
      _gpx
          .replaceFirst('<type>running</type>', '<type>1</type>')
          .replaceFirst('<name>Thursday Morning Run</name>', ''),
    );
    expect(a.sport, SportType.ride);
    expect(a.name, isNull);
  });

  test('a route without times is refused', () {
    const route = '''<gpx xmlns="http://www.topografix.com/GPX/1/1">
      <rte><rtept lat="1" lon="2"/><rtept lat="1.1" lon="2"/></rte></gpx>''';
    expect(() => readGpx(route), throwsA(isA<ImportFormatException>()));
  });

  test('not XML is refused', () {
    expect(() => readGpx('hello'), throwsA(isA<ImportFormatException>()));
  });
}
