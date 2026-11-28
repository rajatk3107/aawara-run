/// One stored best effort: how far, how long, when, and in which activity.
class EffortSample {
  const EffortSample({
    required this.meters,
    required this.time,
    required this.date,
    required this.activityId,
  });

  final double meters;
  final Duration time;
  final DateTime date;
  final String activityId;
}
