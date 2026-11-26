import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/application/start_run.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/location/device_location_source.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// A device source whose permission state is scripted, so the refusal paths
/// can be exercised without a real platform channel.
class _FakeDeviceSource extends DeviceLocationSource {
  _FakeDeviceSource({required this.granted, required this.servicesOn});

  final bool granted;
  final bool servicesOn;
  bool disposed = false;

  @override
  Future<bool> ensurePermission() async => granted;

  @override
  Future<bool> locationServicesEnabled() async => servicesOn;

  @override
  Future<void> start() async {}

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

void main() {
  late AppDatabase db;
  late ActivityRepository activities;
  late PrRepository prs;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    activities = ActivityRepository(db);
    prs = PrRepository(db);
  });

  tearDown(() async => db.close());

  group('Starting a run never simulates', () {
    test('denied permission refuses and records nothing', () async {
      final controller = RunController(activities: activities, prs: prs);
      final source = _FakeDeviceSource(granted: false, servicesOn: true);

      final outcome = await startRunWith(
        controller,
        autoLoopDetection: true,
        source: source,
      );

      expect(outcome, StartOutcome.permissionDenied);
      expect(controller.isRecording, isFalse);
      expect(controller.stats.distanceMeters, 0);
      expect(source.disposed, isTrue);
      controller.dispose();
    });

    test('location services off is reported distinctly', () async {
      final controller = RunController(activities: activities, prs: prs);
      final source = _FakeDeviceSource(granted: false, servicesOn: false);

      final outcome = await startRunWith(
        controller,
        autoLoopDetection: true,
        source: source,
      );

      expect(outcome, StartOutcome.servicesDisabled);
      expect(controller.isRecording, isFalse);
      controller.dispose();
    });

    test('granted permission starts real recording', () async {
      final controller = RunController(activities: activities, prs: prs);
      final source = _FakeDeviceSource(granted: true, servicesOn: true);

      final outcome = await startRunWith(
        controller,
        autoLoopDetection: true,
        source: source,
      );

      expect(outcome, StartOutcome.started);
      expect(controller.isRecording, isTrue);
      controller.dispose();
    });

    test('a second start while recording is a no-op', () async {
      final controller = RunController(activities: activities, prs: prs);
      await startRunWith(
        controller,
        autoLoopDetection: true,
        source: _FakeDeviceSource(granted: true, servicesOn: true),
      );
      final firstId = controller.activityId;

      final outcome = await startRunWith(
        controller,
        autoLoopDetection: true,
        source: _FakeDeviceSource(granted: true, servicesOn: true),
      );

      expect(outcome, StartOutcome.alreadyRecording);
      expect(controller.activityId, firstId);
      controller.dispose();
    });
  });
}
