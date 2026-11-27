import '../../domain/repositories/demo_controls.dart';
import '../datasources/mock_location_server.dart';
import 'device_connectivity_monitor.dart';

class DemoControlsImpl implements DemoControls {
  DemoControlsImpl(this._connectivity, this._server);

  final DeviceConnectivityMonitor _connectivity;
  final MockLocationServer _server;

  @override
  bool get forcedOffline => _connectivity.forcedOffline;

  @override
  ServerMode get serverMode => _server.mode;

  @override
  ServerStats get serverStats => ServerStats(
        stored: _server.records.length,
        duplicatesIgnored: _server.duplicatesIgnored,
      );

  @override
  void setForcedOffline(bool value) => _connectivity.forcedOffline = value;

  @override
  void setServerMode(ServerMode mode) => _server.mode = mode;
}
