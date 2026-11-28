import '../engines/route_privacy.dart';

/// A route you can follow while recording.
class SavedRoute {
  const SavedRoute({
    required this.id,
    required this.name,
    required this.meters,
    required this.points,
    required this.createdAt,
    this.gain,
    this.elevations,
    this.sourceActivityId,
  });

  final String id;
  final String name;
  final double meters;

  /// Total climb in metres; null when unknown.
  final double? gain;
  final List<RoutePoint> points;

  /// Height per point, when known.
  final List<double>? elevations;
  final String? sourceActivityId;
  final DateTime createdAt;

  SavedRoute copyWith({String? name}) => SavedRoute(
    id: id,
    name: name ?? this.name,
    meters: meters,
    points: points,
    createdAt: createdAt,
    gain: gain,
    elevations: elevations,
    sourceActivityId: sourceActivityId,
  );
}
