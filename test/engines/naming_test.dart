import 'package:aawara_run/domain/models/activity_naming.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime at(int hour) => DateTime(2026, 11, 27, hour, 30);

  test('default names follow the time of day and sport', () {
    expect(defaultActivityName(SportType.run, at(6)), 'Morning Run');
    expect(defaultActivityName(SportType.ride, at(12)), 'Midday Ride');
    expect(defaultActivityName(SportType.walk, at(17)), 'Afternoon Walk');
    expect(defaultActivityName(SportType.hike, at(20)), 'Evening Hike');
    expect(defaultActivityName(SportType.yoga, at(23)), 'Night Yoga');
  });

  test('boundaries: 11:00 is Midday, 15:00 Afternoon, 19:00 Evening, 22:00 Night',
      () {
    DateTime on(int h) => DateTime(2026, 11, 27, h);
    expect(defaultActivityName(SportType.run, on(10)), 'Morning Run');
    expect(defaultActivityName(SportType.run, on(11)), 'Midday Run');
    expect(defaultActivityName(SportType.run, on(15)), 'Afternoon Run');
    expect(defaultActivityName(SportType.run, on(19)), 'Evening Run');
    expect(defaultActivityName(SportType.run, on(22)), 'Night Run');
  });

  test('uses the sport label for other sports', () {
    expect(defaultActivityName(SportType.trailRun, at(7)), 'Morning Trail Run');
    expect(defaultActivityName(SportType.weightTraining, at(18)),
        'Afternoon Weight Training');
  });
}
