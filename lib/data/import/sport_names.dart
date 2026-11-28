import '../../domain/models/sport.dart';

/// The sport for a name used by Strava exports, GPX `<type>` and TCX
/// `Sport=`, or null when it isn't recognised.
SportType? sportFromName(String? raw) {
  if (raw == null) return null;
  final name = raw.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
  if (name.isEmpty) return null;
  return switch (name) {
    // Strava's numeric GPX types.
    '1' => SportType.ride,
    '9' => SportType.run,
    '10' => SportType.walk,
    'run' || 'running' || 'virtualrun' || 'treadmill' => SportType.run,
    'trailrun' || 'trailrunning' => SportType.trailRun,
    'walk' || 'walking' => SportType.walk,
    'hike' || 'hiking' => SportType.hike,
    'wheelchair' => SportType.wheelchair,
    'ride' ||
    'cycling' ||
    'biking' ||
    'virtualride' ||
    'roadbiking' => SportType.ride,
    'mountainbikeride' || 'mountainbiking' => SportType.mountainBikeRide,
    'gravelride' || 'gravelcycling' => SportType.gravelRide,
    'ebikeride' || 'emountainbikeride' => SportType.eBikeRide,
    'weighttraining' || 'strengthtraining' => SportType.weightTraining,
    'hiit' || 'crossfit' => SportType.hiit,
    'yoga' => SportType.yoga,
    'elliptical' => SportType.elliptical,
    'stairstepper' => SportType.stairStepper,
    'swim' || 'swimming' => SportType.swim,
    'workout' ||
    'other' ||
    'training' ||
    'fitnessequipment' => SportType.workout,
    _ => null,
  };
}
