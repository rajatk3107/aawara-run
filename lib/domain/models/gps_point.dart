import 'package:aawara_run/core/utils/geo.dart';

/// A single raw GPS observation.
class GpsPoint {
  const GpsPoint({
    required this.lat,
    required this.lon,
    required this.timestamp,
    this.altitude,
    this.accuracy,
    this.speed,
    this.bearing,
  });

  final double lat;
  final double lon;
  final DateTime timestamp;
  final double? altitude;

  /// Horizontal accuracy in metres (68% confidence radius).
  final double? accuracy;

  /// GPS-reported speed in m/s, when the platform provides it.
  final double? speed;

  /// GPS-reported bearing in degrees, when available.
  final double? bearing;

  double distanceTo(GpsPoint other) => Geo.distance(lat, lon, other.lat, other.lon);

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lon': lon,
        'ts': timestamp.millisecondsSinceEpoch,
        'alt': altitude,
        'acc': accuracy,
        'spd': speed,
        'brg': bearing,
      };

  factory GpsPoint.fromJson(Map<String, dynamic> json) => GpsPoint(
        lat: (json['lat'] as num).toDouble(),
        lon: (json['lon'] as num).toDouble(),
        timestamp: DateTime.fromMillisecondsSinceEpoch(json['ts'] as int),
        altitude: (json['alt'] as num?)?.toDouble(),
        accuracy: (json['acc'] as num?)?.toDouble(),
        speed: (json['spd'] as num?)?.toDouble(),
        bearing: (json['brg'] as num?)?.toDouble(),
      );

  @override
  String toString() =>
      'GpsPoint(${lat.toStringAsFixed(6)}, ${lon.toStringAsFixed(6)}, '
      'acc=${accuracy?.toStringAsFixed(1)})';
}

/// A GPS point that survived filtering, annotated with cumulative distance.
///
/// This is the canonical input to every analytics engine: splits, milestones,
/// rolling PRs and loop detection all read from this list.
class TrackPoint {
  const TrackPoint({
    required this.point,
    required this.cumulativeMeters,
    required this.elapsed,
    required this.moving,
    this.elevationGain = 0,
  });

  final GpsPoint point;

  /// Distance from the start of the activity, in metres.
  final double cumulativeMeters;

  /// Wall-clock time since activity start (includes pauses).
  final Duration elapsed;

  /// Time since activity start excluding paused intervals.
  final Duration moving;

  /// Cumulative elevation gain up to this point, in metres.
  final double elevationGain;

  double get lat => point.lat;
  double get lon => point.lon;
  DateTime get timestamp => point.timestamp;
  double? get accuracy => point.accuracy;

  /// Instantaneous pace in seconds/km derived from the previous segment.
  double paceFrom(TrackPoint previous) {
    final dt = moving.inMilliseconds - previous.moving.inMilliseconds;
    final dd = cumulativeMeters - previous.cumulativeMeters;
    if (dt <= 0 || dd <= 0.5) return 0;
    return (dt / 1000.0) / (dd / 1000.0);
  }

  TrackPoint copyWith({
    double? cumulativeMeters,
    Duration? elapsed,
    Duration? moving,
    double? elevationGain,
  }) {
    return TrackPoint(
      point: point,
      cumulativeMeters: cumulativeMeters ?? this.cumulativeMeters,
      elapsed: elapsed ?? this.elapsed,
      moving: moving ?? this.moving,
      elevationGain: elevationGain ?? this.elevationGain,
    );
  }
}

/// A distance boundary resolved by interpolating between two track points.
class DistanceCrossing {
  const DistanceCrossing({
    required this.meters,
    required this.timestamp,
    required this.moving,
    required this.lat,
    required this.lon,
  });

  final double meters;
  final DateTime timestamp;
  final Duration moving;
  final double lat;
  final double lon;
}
