import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/location/device_location_source.dart';
import '../domain/models/sport.dart';
import 'providers.dart';
import 'run_controller.dart';

/// Outcome of a start attempt, so the UI can explain a refusal.
enum StartOutcome {
  /// Real GPS is recording.
  started,

  /// A run was already in progress; nothing changed.
  alreadyRecording,

  /// Location permission was denied.
  permissionDenied,

  /// Location services are switched off at the OS level.
  servicesDisabled,
}

/// Starts a recording session using real device GPS.
///
/// There is deliberately **no simulated fallback**. Silently substituting a
/// scripted route made a broken GPS look like a working run: the timer moved,
/// the map drew a loop, and the numbers were fiction. If location is not
/// available the caller gets a reason and shows it, so the runner can fix the
/// permission instead of recording a fake activity.
Future<StartOutcome> startRun(
  WidgetRef ref, {
  required bool autoLoopDetection,
  SportType sport = SportType.run,
}) {
  return startRunWith(
    ref.read(runControllerProvider),
    autoLoopDetection: autoLoopDetection,
    source: ref.read(locationSourceFactoryProvider)(),
    sport: sport,
  );
}

/// Testable core of [startRun], with the location source injected.
Future<StartOutcome> startRunWith(
  RunController controller, {
  required bool autoLoopDetection,
  DeviceLocationSource? source,
  SportType sport = SportType.run,
}) async {
  if (controller.isRecording) return StartOutcome.alreadyRecording;

  final device = source ?? DeviceLocationSource();

  if (!await device.ensurePermission()) {
    final servicesOn = await device.locationServicesEnabled();
    device.dispose();
    return servicesOn
        ? StartOutcome.permissionDenied
        : StartOutcome.servicesDisabled;
  }

  await controller.start(
    device,
    autoLoopDetection: autoLoopDetection,
    sport: sport,
  );
  return StartOutcome.started;
}
