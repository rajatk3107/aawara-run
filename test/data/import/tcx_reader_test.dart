import 'package:aawara_run/data/import/imported_activity.dart';
import 'package:aawara_run/data/import/tcx_reader.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

const _tcx = '''<?xml version="1.0" encoding="UTF-8"?>
<TrainingCenterDatabase xmlns="http://www.garmin.com/xmlschemas/TrainingCenterDatabase/v2">
 <Activities>
  <Activity Sport="Running">
   <Id>2026-11-12T01:45:03Z</Id>
   <Lap StartTime="2026-11-12T01:45:03Z">
    <TotalTimeSeconds>1200</TotalTimeSeconds><DistanceMeters>3000</DistanceMeters><Calories>220</Calories>
    <Track>
     <Trackpoint><Time>2026-11-12T01:45:03Z</Time>
      <Position><LatitudeDegrees>12.9716</LatitudeDegrees><LongitudeDegrees>77.5946</LongitudeDegrees></Position>
      <AltitudeMeters>920</AltitudeMeters><HeartRateBpm><Value>130</Value></HeartRateBpm></Trackpoint>
     <Trackpoint><Time>2026-11-12T01:45:05Z</Time></Trackpoint>
     <Trackpoint><Time>2026-11-12T01:45:13Z</Time>
      <Position><LatitudeDegrees>12.9720</LatitudeDegrees><LongitudeDegrees>77.5946</LongitudeDegrees></Position></Trackpoint>
    </Track>
   </Lap>
   <Lap StartTime="2026-11-12T02:05:03Z">
    <TotalTimeSeconds>800</TotalTimeSeconds><DistanceMeters>2030</DistanceMeters><Calories>160</Calories>
   </Lap>
   <Notes>Felt strong</Notes>
  </Activity>
 </Activities>
</TrainingCenterDatabase>''';

void main() {
  test('reads sport, points with position, heart rate and lap totals', () {
    final a = readTcx(_tcx);
    expect(a.sport, SportType.run);
    expect(a.startedAt, DateTime.utc(2026, 11, 12, 1, 45, 3));
    expect(
      a.points,
      hasLength(2),
      reason: 'the point without a position is dropped',
    );
    expect(a.points.first.altitude, 920);
    expect(a.heartRate, [130, null]);
    expect(a.distanceMeters, 5030);
    expect(a.moving, const Duration(seconds: 2000));
    expect(a.calories, 380);
    expect(a.description, 'Felt strong');
  });

  test('an indoor activity has totals but no points', () {
    final indoor = _tcx.replaceAll(
      RegExp(r'<Position>.*?</Position>', dotAll: true),
      '',
    );
    final a = readTcx(indoor);
    expect(a.points, isEmpty);
    expect(a.distanceMeters, 5030);
  });

  test('a file with no activity is refused', () {
    expect(
      () => readTcx(
        '<TrainingCenterDatabase><Activities/></TrainingCenterDatabase>',
      ),
      throwsA(isA<ImportFormatException>()),
    );
  });
}
