enum ServerMode {
  /// Accepts uploads.
  healthy,

  /// Answers 503 without storing anything.
  unavailable,

  /// Stores the record but the acknowledgement is lost.
  lostAck,

  /// Answers 422, a permanent rejection.
  rejecting,
}

class ServerStats {
  const ServerStats({this.stored = 0, this.duplicatesIgnored = 0});

  final int stored;
  final int duplicatesIgnored;
}

/// Switches used to demonstrate failure scenarios. A production build would not
/// include an implementation of this contract.
abstract interface class DemoControls {
  bool get forcedOffline;
  ServerMode get serverMode;
  ServerStats get serverStats;

  void setForcedOffline(bool value);
  void setServerMode(ServerMode mode);
}
