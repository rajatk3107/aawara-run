import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/device/heart_rate_sensor.dart';
import '../widgets/common.dart';

/// Pair a Bluetooth heart-rate sensor and see it working.
class SensorScreen extends ConsumerStatefulWidget {
  const SensorScreen({super.key});

  @override
  ConsumerState<SensorScreen> createState() => _SensorScreenState();
}

class _SensorScreenState extends ConsumerState<SensorScreen> {
  final _found = <String, HrDevice>{};
  StreamSubscription<HrDevice>? _scan;
  StreamSubscription<int?>? _live;
  String? _liveId;
  int? _bpm;
  bool _scanning = false;
  String? _message;
  Timer? _scanTimer;

  /// Read once: `ref` can't be used in [dispose].
  late final HeartRateSensor _sensor = ref.read(heartRateSensorProvider);

  /// Whether this screen opened the connection (and so must close it).
  bool _ownsConnection = false;

  @override
  void initState() {
    super.initState();
    _sensor; // resolve while ref is usable
  }

  /// The recorder owns the sensor during a run; this screen only listens
  /// when nothing is being recorded.
  bool get _recording =>
      ref.exists(runControllerProvider) &&
      ref.read(runControllerProvider).isRecording;

  @override
  void dispose() {
    _scanTimer?.cancel();
    _scan?.cancel();
    _live?.cancel();
    if (_ownsConnection) unawaited(_sensor.disconnect());
    super.dispose();
  }

  Future<void> _startScan() async {
    if (!await _sensor.ensurePermission()) {
      setState(
        () => _message =
            'Bluetooth permission is needed to find sensors. Allow "Nearby '
            'devices" for Aawara Run in Android settings.',
      );
      return;
    }
    await _scan?.cancel();
    setState(() {
      _message = null;
      _scanning = true;
      _found.clear();
    });
    _scan = _sensor.scan().listen((d) {
      if (mounted) setState(() => _found[d.id] = d);
    });
    _scanTimer?.cancel();
    _scanTimer = Timer(const Duration(seconds: 20), () {
      if (mounted) setState(() => _scanning = false);
    });
  }

  Future<void> _pair(HrDevice d) async {
    await _scan?.cancel();
    await _sensor.stopScan();
    await ref
        .read(settingsProvider.notifier)
        .mutate((s) => s.copyWith(hrSensorId: d.id, hrSensorName: d.name));
    _scanTimer?.cancel();
    setState(() {
      _scanning = false;
      _found.clear();
    });
    _listen(d.id);
  }

  void _listen(String id) {
    if (_recording || _liveId == id) return;
    _live?.cancel();
    _liveId = id;
    _ownsConnection = true;
    _live = _sensor.connect(id).listen((b) {
      if (mounted) setState(() => _bpm = b);
    });
  }

  Future<void> _forget() async {
    await _live?.cancel();
    _live = null;
    if (_ownsConnection) await _sensor.disconnect();
    _ownsConnection = false;
    _liveId = null;
    await ref
        .read(settingsProvider.notifier)
        .mutate((s) => s.copyWith(forgetSensor: true));
    if (mounted) setState(() => _bpm = null);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final pairedId = settings?.hrSensorId;
    if (pairedId != null && _liveId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _listen(pairedId);
      });
    }
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Heart rate monitor'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          if (pairedId != null) ...[
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.favorite_rounded, color: Color(0xFFE5534B)),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings?.hrSensorName ?? 'Heart rate sensor',
                          style: AppText.bodyStrong,
                        ),
                        Text(
                          _bpm == null ? 'Waiting for a reading…' : 'Connected',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ),
                  if (_bpm != null) ...[
                    Text(
                      '$_bpm',
                      key: const Key('sensor-bpm'),
                      style: AppText.metric(size: 30),
                    ),
                    const SizedBox(width: 4),
                    Text('bpm', style: AppText.caption),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('sensor-forget'),
                onPressed: _forget,
                child: const Text('Forget this sensor'),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
          ],
          GhostButton(
            key: const Key('sensor-scan'),
            label: _scanning ? 'Looking for sensors…' : 'Find sensors',
            icon: Icons.bluetooth_searching_rounded,
            height: 48,
            onPressed: _scanning ? null : _startScan,
          ),
          if (_message != null) ...[
            const SizedBox(height: AppSpace.md),
            Text(
              _message!,
              style: AppText.caption.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: AppSpace.md),
          for (final d in _found.values)
            Card(
              color: AppColors.surface,
              child: ListTile(
                key: Key('sensor-device-${d.id}'),
                leading: const Icon(Icons.monitor_heart_outlined),
                title: Text(d.name),
                subtitle: Text(d.id),
                trailing: const Text('Pair'),
                onTap: () => _pair(d),
              ),
            ),
          const SizedBox(height: AppSpace.xl),
          Text('HOW TO CONNECT', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          Text(
            'WHOOP: open the WHOOP app, go to your strap\'s settings and turn on '
            'Broadcast heart rate, then tap Find sensors.\n\n'
            'Chest straps and armbands: put the strap on (most wake when they '
            'touch skin), then tap Find sensors.\n\n'
            'Once paired, your heart rate is recorded with every run.',
            style: AppText.body,
          ),
        ],
      ),
    );
  }
}
