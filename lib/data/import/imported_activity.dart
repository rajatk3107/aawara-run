import '../../domain/models/gps_point.dart';
import '../../domain/models/sport.dart';

/// A file that isn't something we can import. [message] is shown as is.
class ImportFormatException implements Exception {
  const ImportFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// One activity read from a GPX, TCX or FIT file, before it is saved.
/// Totals are what the file itself reports; the app recomputes its own
/// from [points] when there are any.
class ImportedActivity {
  const ImportedActivity({
    this.name,
    this.sport,
    this.startedAt,
    this.points = const [],
    this.heartRate = const [],
    this.distanceMeters,
    this.elapsed,
    this.moving,
    this.calories,
    this.description,
  });

  final String? name;
  final SportType? sport;
  final DateTime? startedAt;
  final List<GpsPoint> points;

  /// Beats per minute per point (same length as [points]); null where the
  /// file had none.
  final List<int?> heartRate;
  final double? distanceMeters;
  final Duration? elapsed;
  final Duration? moving;
  final int? calories;
  final String? description;
}
