import 'dart:math' as math;

/// Geodesic helpers used by the tracking and analytics engines.
///
/// All distances are metres, all bearings are degrees in [0, 360).
class Geo {
  const Geo._();

  static const double earthRadiusMeters = 6371008.8;

  /// Great-circle distance between two coordinates (Haversine).
  static double distance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return 2 * earthRadiusMeters * math.asin(math.min(1, math.sqrt(a)));
  }

  /// Initial bearing from point 1 to point 2, in degrees.
  static double bearing(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLon = _rad(lon2 - lon1);
    final y = math.sin(dLon) * math.cos(_rad(lat2));
    final x = math.cos(_rad(lat1)) * math.sin(_rad(lat2)) -
        math.sin(_rad(lat1)) * math.cos(_rad(lat2)) * math.cos(dLon);
    return (_deg(math.atan2(y, x)) + 360) % 360;
  }

  /// Smallest absolute difference between two bearings, in degrees.
  static double bearingDelta(double a, double b) {
    final d = (a - b).abs() % 360;
    return d > 180 ? 360 - d : d;
  }

  /// Linear interpolation between two coordinates.
  static (double, double) interpolate(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
    double t,
  ) {
    return (lat1 + (lat2 - lat1) * t, lon1 + (lon2 - lon1) * t);
  }

  /// Offsets a coordinate by a metre delta on each axis (small-area approx).
  static (double, double) offset(
    double lat,
    double lon,
    double northMeters,
    double eastMeters,
  ) {
    final dLat = northMeters / earthRadiusMeters;
    final dLon = eastMeters /
        (earthRadiusMeters * math.cos(_rad(lat)).clamp(1e-6, 1.0));
    return (lat + _deg(dLat), lon + _deg(dLon));
  }

  static double _rad(double deg) => deg * math.pi / 180.0;
  static double _deg(double rad) => rad * 180.0 / math.pi;
}
