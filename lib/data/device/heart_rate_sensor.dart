import 'dart:async';

import 'package:flutter/services.dart';

import '../../domain/engines/heart_rate.dart';

/// A Bluetooth heart-rate sensor seen in a scan.
class HrDevice {
  const HrDevice(this.id, this.name, this.rssi);
  final String id;
  final String name;
  final int rssi;
}

/// A standard Bluetooth heart-rate sensor (service 0x180D): a chest strap,
/// an armband, or a WHOOP with "Broadcast heart rate" on.
abstract class HeartRateSensor {
  /// Asks for Bluetooth permission if needed; false when refused.
  Future<bool> ensurePermission();

  /// Sensors nearby, as they're found, until [stopScan].
  Stream<HrDevice> scan();
  Future<void> stopScan();

  /// Beats per minute from [deviceId]; null while disconnected. Keeps
  /// reconnecting until [disconnect].
  Stream<int?> connect(String deviceId);
  Future<void> disconnect();
}

/// Android's Bluetooth LE through the `aawara/hr` channels (MainActivity).
class AndroidHeartRateSensor implements HeartRateSensor {
  AndroidHeartRateSensor();

  static const _methods = MethodChannel('aawara/hr');
  static const _events = EventChannel('aawara/hr/events');
  Stream<Map<Object?, Object?>>? _stream;

  Stream<Map<Object?, Object?>> get _all => _stream ??= _events
      .receiveBroadcastStream()
      .map((e) => (e as Map).cast<Object?, Object?>())
      .asBroadcastStream();

  @override
  Future<bool> ensurePermission() async {
    try {
      return await _methods.invokeMethod<bool>('permission') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Stream<HrDevice> scan() {
    unawaited(_methods.invokeMethod('scan'));
    return _all
        .where((e) => e['type'] == 'device')
        .map(
          (e) => HrDevice(
            e['id'] as String,
            (e['name'] as String?) ?? 'Heart rate sensor',
            (e['rssi'] as int?) ?? 0,
          ),
        );
  }

  @override
  Future<void> stopScan() => _methods.invokeMethod('stopScan');

  @override
  Stream<int?> connect(String deviceId) {
    unawaited(_methods.invokeMethod('connect', {'id': deviceId}));
    return _all
        .where((e) => e['type'] == 'hr' || e['type'] == 'disconnected')
        .map(
          (e) => e['type'] == 'hr'
              ? parseHeartRateMeasurement((e['bytes'] as List).cast<int>())
              : null,
        );
  }

  @override
  Future<void> disconnect() => _methods.invokeMethod('disconnect');
}
