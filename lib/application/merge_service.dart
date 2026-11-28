import '../data/repositories/activity_repository.dart';
import '../data/repositories/photo_repository.dart';
import '../data/repositories/segment_repository.dart';
import 'records_service.dart';

/// Combines activities into one: duplicates collapse, pieces join, and
/// details, photos and weather are kept from all of them.
class MergeService {
  MergeService({
    required this.activities,
    required this.photos,
    required this.records,
    this.segments,
  });

  final ActivityRepository activities;
  final PhotoRepository photos;
  final RecordsService records;
  final SegmentRepository? segments;

  /// Merges [otherIds] into [primaryId]; the others are removed. Throws
  /// [ArgumentError] without at least one other activity.
  Future<void> merge(
    String primaryId,
    List<String> otherIds, {
    List<double> customDistances = const [],
    void Function(int done, int total)? onProgress,
  }) async {
    if (otherIds.isEmpty ||
        otherIds.contains(primaryId) ||
        otherIds.toSet().length != otherIds.length) {
      throw ArgumentError('Pick at least one other activity to merge');
    }
    for (final id in otherIds) {
      await photos.moveAll(id, primaryId);
    }
    await activities.merge(primaryId, otherIds);
    for (final id in otherIds) {
      await photos.deleteFilesFor(id);
    }
    await records.rebuildAll(
      customDistances: customDistances,
      onProgress: onProgress,
    );
    await segments?.matchActivity(primaryId);
  }
}
