import 'dart:async';
import 'dart:io' show Platform;

import 'package:geolocator/geolocator.dart';

import '../../application/run_controller.dart';
import '../../domain/models/gps_point.dart';

/// Real device GPS via the platform location services.
///
/// Sampling strategy: 1 Hz with no distance filter.
///
/// This matches what Strava and Garmin-class apps do. A distance filter looks
/// attractive for battery, but it starves the track: the OS withholds fixes
/// until the runner has moved the threshold, so corners get chorded and short
/// intervals are lost entirely. That systematically *under*-records distance
/// and therefore over-states pace. One fix per second is the standard cadence
/// for running analysis.
class DeviceLocationSource implements LocationSource {
  DeviceLocationSource({
    this.distanceFilterMeters = 0,
    this.interval = const Duration(seconds: 1),
  });

  final int distanceFilterMeters;
  final Duration interval;

  /// Upper bound on each permission round-trip. A prompt the runner never
  /// answers must not leave the start button looking dead.
  static const Duration _permissionTimeout = Duration(seconds: 15);

  final _controller = StreamController<GpsPoint>.broadcast();
  StreamSubscription<Position>? _positionSub;

  /// Set when the source could not start (permission denied, services off).
  /// The controller surfaces this instead of silently recording nothing.
  String? failureReason;

  @override
  Stream<GpsPoint> get stream => _controller.stream;

  /// Whether the OS-level location switch is on.
  ///
  /// Distinct from permission: the runner can grant permission and still have
  /// location turned off, and the two need different fixes. Platforms that
  /// cannot answer (web without a secure context) report `true` so the
  /// permission check decides.
  Future<bool> locationServicesEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      return true;
    }
  }

  /// Requests permission, returning false when the user declines or location
  /// services are disabled.
  ///
  /// Never throws and never hangs: a platform channel error or an unanswered
  /// prompt is treated as "not granted" so the caller can explain it instead
  /// of the tap silently doing nothing.
  Future<bool> ensurePermission() async {
    try {
      final servicesOn = await Geolocator.isLocationServiceEnabled().timeout(
        _permissionTimeout,
        onTimeout: () => false,
      );
      if (!servicesOn) return false;

      var permission = await Geolocator.checkPermission().timeout(
        _permissionTimeout,
        onTimeout: () => LocationPermission.denied,
      );
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission().timeout(
          _permissionTimeout,
          onTimeout: () => LocationPermission.denied,
        );
      }
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> start() async {
    final granted = await ensurePermission();
    if (!granted) {
      failureReason = await locationServicesEnabled()
          ? 'Location permission denied'
          : 'Location services are turned off';
      return;
    }
    failureReason = null;

    final androidSettings = AndroidSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: distanceFilterMeters,
      intervalDuration: interval,
      foregroundNotificationConfig: const ForegroundNotificationConfig(
        notificationTitle: 'Aawara Run is recording',
        notificationText: 'Your run is being tracked in the background.',
        enableWakeLock: true,
      ),
    );

    final appleSettings = AppleSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      activityType: ActivityType.fitness,
      distanceFilter: distanceFilterMeters,
      pauseLocationUpdatesAutomatically: false,
      showBackgroundLocationIndicator: true,
      allowBackgroundLocationUpdates: true,
    );

    _positionSub =
        Geolocator.getPositionStream(
          locationSettings: Platform.isAndroid
              ? androidSettings
              : appleSettings,
        ).listen((position) {
          _controller.add(
            GpsPoint(
              lat: position.latitude,
              lon: position.longitude,
              timestamp: position.timestamp,
              altitude: position.altitude,
              accuracy: position.accuracy,
              speed: position.speed,
              bearing: position.heading,
            ),
          );
        }, onError: (Object _) {});
  }

  @override
  Future<void> stop() async {
    await _positionSub?.cancel();
    _positionSub = null;
  }

  void dispose() {
    _positionSub?.cancel();
    _controller.close();
  }
}
