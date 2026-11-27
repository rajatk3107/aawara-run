/// One run on the same route as another, for "Same route" comparisons.
class MatchedActivity {
  const MatchedActivity({
    required this.activityId,
    required this.name,
    required this.startedAt,
    required this.distanceMeters,
    required this.moving,
    required this.paceSecondsPerKm,
  });

  final String activityId;
  final String name;
  final DateTime startedAt;
  final double distanceMeters;
  final Duration moving;
  final double paceSecondsPerKm;
}
