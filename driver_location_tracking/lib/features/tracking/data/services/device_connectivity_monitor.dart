import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../domain/repositories/connectivity_monitor.dart';

/// Connectivity from the OS, with a manual offline override for demos.
///
/// A network interface does not guarantee internet access. Upload errors are
/// therefore still handled by the retry logic.
class DeviceConnectivityMonitor implements ConnectivityMonitor {
  DeviceConnectivityMonitor([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      _emit(!_forcedOffline && _hasNetwork(results));
    });
  }

  final Connectivity _connectivity;
  final _status = StreamController<bool>.broadcast();
  late final StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _forcedOffline = false;
  bool? _lastEmitted;

  bool get forcedOffline => _forcedOffline;

  set forcedOffline(bool value) {
    _forcedOffline = value;
    unawaited(isOnline.then(_emit));
  }

  @override
  Future<bool> get isOnline async {
    if (_forcedOffline) return false;
    return _hasNetwork(await _connectivity.checkConnectivity());
  }

  @override
  Stream<bool> get onStatusChange => _status.stream;

  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  void _emit(bool online) {
    if (_status.isClosed || online == _lastEmitted) return;
    _lastEmitted = online;
    _status.add(online);
  }

  Future<void> dispose() async {
    await _subscription.cancel();
    await _status.close();
  }
}
