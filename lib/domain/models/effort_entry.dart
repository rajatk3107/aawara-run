/// One stored best effort at a distance, with the activity it came from.
class EffortEntry {
  const EffortEntry({
    required this.activityId,
    required this.activityName,
    required this.startedAt,
    required this.seconds,
  });

  final String activityId;
  final String activityName;
  final DateTime startedAt;
  final int seconds;
}
