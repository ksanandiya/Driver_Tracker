import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../features/tracking/data/datasources/gps_location_source.dart';
import '../features/tracking/data/datasources/location_local_data_source.dart';
import '../features/tracking/data/datasources/mock_location_server.dart';
import '../features/tracking/data/datasources/rest_location_uploader.dart';
import '../features/tracking/data/datasources/simulated_location_source.dart';
import '../features/tracking/data/repositories/location_repository_impl.dart';
import '../features/tracking/data/services/demo_controls_impl.dart';
import '../features/tracking/data/services/device_connectivity_monitor.dart';
import '../features/tracking/data/services/uuid_id_generator.dart';
import '../features/tracking/domain/entities/location_source_type.dart';
import '../features/tracking/domain/repositories/connectivity_monitor.dart';
import '../features/tracking/domain/repositories/demo_controls.dart';
import '../features/tracking/domain/services/sync_coordinator.dart';
import '../features/tracking/domain/services/tracking_service.dart';
import '../features/tracking/domain/usecases/capture_location.dart';
import '../features/tracking/domain/usecases/get_sync_overview.dart';
import '../features/tracking/domain/usecases/retry_failed_locations.dart';
import '../features/tracking/domain/usecases/sync_pending_locations.dart';

/// Composition root: the only place that knows the concrete implementations.
/// The objects live as long as the application process.
class Dependencies {
  Dependencies._({
    required this.trackingService,
    required this.syncCoordinator,
    required this.getSyncOverview,
    required this.retryFailed,
    required this.connectivity,
    required this.demoControls,
  });

  final TrackingService trackingService;
  final SyncCoordinator syncCoordinator;
  final GetSyncOverview getSyncOverview;
  final RetryFailedLocations retryFailed;
  final ConnectivityMonitor connectivity;
  final DemoControls demoControls;

  static Future<Dependencies> create() async {
    final local = await LocationLocalDataSource.open(
      factory: databaseFactory,
      path: p.join(await getDatabasesPath(), 'driver_tracker.db'),
    );
    final repository = LocationRepositoryImpl(local);
    final connectivity = DeviceConnectivityMonitor();
    final server = MockLocationServer();
    final uploader = RestLocationUploader(
      server.client,
      baseUrl: Uri.parse('https://mock.api/v1/'),
    );

    final syncPending = SyncPendingLocations(
      repository: repository,
      uploader: uploader,
      connectivity: connectivity,
    );
    final coordinator = SyncCoordinator(
      repository: repository,
      connectivity: connectivity,
      syncPending: syncPending,
    );
    final trackingService = TrackingService(
      sources: {
        LocationSourceType.simulated: SimulatedLocationSource(),
        LocationSourceType.gps: const GpsLocationSource(),
      },
      captureLocation: CaptureLocation(
        repository,
        const UuidIdGenerator(),
        driverId: 'driver-001',
      ),
      onCaptured: coordinator.requestSync,
    );

    return Dependencies._(
      trackingService: trackingService,
      syncCoordinator: coordinator,
      getSyncOverview: GetSyncOverview(repository),
      retryFailed: RetryFailedLocations(repository),
      connectivity: connectivity,
      demoControls: DemoControlsImpl(connectivity, server),
    );
  }
}
