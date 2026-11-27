/// A photo attached to an activity. [path] is absolute on this device.
class ActivityPhoto {
  const ActivityPhoto({
    required this.id,
    required this.activityId,
    required this.path,
    required this.addedAt,
  });

  final String id;
  final String activityId;
  final String path;
  final DateTime addedAt;
}

/// A photo with the activity it belongs to, for the all-photos grid.
class PhotoWithActivity {
  const PhotoWithActivity({
    required this.photo,
    required this.activityName,
    required this.startedAt,
  });

  final ActivityPhoto photo;
  final String activityName;
  final DateTime startedAt;
}
