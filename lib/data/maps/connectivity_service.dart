import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Tracks whether the device currently has a network route.
///
/// This is a *hint*, not a guarantee: a connected Wi-Fi network can still have
/// no internet. The map therefore treats a failed tile fetch as authoritative
/// and falls back to the offline renderer regardless of what this reports.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;
  final _controller = StreamController<bool>.broadcast();

  bool _online = true;
  bool get isOnline => _online;

  Stream<bool> get changes => _controller.stream;

  Future<void> start() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _online = _hasRoute(results);
      _controller.add(_online);
    } catch (_) {
      // If the platform channel is unavailable, assume online and let tile
      // failures drive the fallback.
      _online = true;
    }

    _sub = _connectivity.onConnectivityChanged.listen(
      (results) {
        final next = _hasRoute(results);
        if (next != _online) {
          _online = next;
          _controller.add(next);
        }
      },
      onError: (Object _) {},
    );
  }

  bool _hasRoute(List<ConnectivityResult> results) {
    return results.any(
      (r) =>
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.ethernet ||
          r == ConnectivityResult.vpn,
    );
  }

  void dispose() {
    _sub?.cancel();
    _controller.close();
  }
}
