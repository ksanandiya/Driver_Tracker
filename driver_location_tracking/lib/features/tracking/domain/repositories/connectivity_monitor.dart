abstract interface class ConnectivityMonitor {
  Future<bool> get isOnline;

  /// Emits `true` when the device comes online and `false` when it goes offline.
  Stream<bool> get onStatusChange;
}
