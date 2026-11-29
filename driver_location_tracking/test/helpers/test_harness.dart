import 'dart:async';
import 'dart:io';

import 'package:driver_location_tracking/features/tracking/data/datasources/location_local_data_source.dart';
import 'package:driver_location_tracking/features/tracking/data/datasources/mock_location_server.dart';
import 'package:driver_location_tracking/features/tracking/data/datasources/rest_location_uploader.dart';
import 'package:driver_location_tracking/features/tracking/data/repositories/location_repository_impl.dart';
import 'package:driver_location_tracking/features/tracking/domain/entities/geo_point.dart';
import 'package:driver_location_tracking/features/tracking/domain/repositories/connectivity_monitor.dart';
import 'package:driver_location_tracking/features/tracking/domain/repositories/id_generator.dart';
import 'package:driver_location_tracking/features/tracking/domain/services/retry_policy.dart';
import 'package:driver_location_tracking/features/tracking/domain/usecases/capture_location.dart';
import 'package:driver_location_tracking/features/tracking/domain/usecases/sync_pending_locations.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class FakeConnectivity implements ConnectivityMonitor {
  FakeConnectivity({this.online = true});

  bool online;
  final _controller = StreamController<bool>.broadcast();

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onStatusChange => _controller.stream;

  void change(bool value) {
    online = value;
    _controller.add(value);
  }

  Future<void> dispose() => _controller.close();
}

class SequentialIds implements IdGenerator {
  SequentialIds([this._next = 1]);

  int _next;

  @override
  String newId() => 'record-${_next++}';
}

/// Real repository, SQLite file and REST client. Only connectivity, the clock
/// and the network transport are fakes.
class TestHarness {
  TestHarness._(this._directory);

  final Directory _directory;
  final connectivity = FakeConnectivity();
  final server = MockLocationServer(latency: Duration.zero);
  final ids = SequentialIds();
  DateTime now = DateTime.utc(2026, 1, 1, 12);

  late LocationRepositoryImpl repository;
  late SyncPendingLocations sync;
  late CaptureLocation capture;

  static Future<TestHarness> create() async {
    sqfliteFfiInit();
    final directory = await Directory.systemTemp.createTemp('driver_tracker');
    final harness = TestHarness._(directory);
    await harness._open();
    return harness;
  }

  Future<void> _open() async {
    final local = await LocationLocalDataSource.open(
      factory: databaseFactoryFfi,
      path: p.join(_directory.path, 'test.db'),
    );
    repository = LocationRepositoryImpl(local);
    capture = CaptureLocation(repository, ids, driverId: 'driver-test');
    sync = SyncPendingLocations(
      repository: repository,
      uploader: RestLocationUploader(
        server.client,
        baseUrl: Uri.parse('https://mock.api/v1/'),
      ),
      connectivity: connectivity,
      retryPolicy: const RetryPolicy(maxServerAttempts: 3),
      clock: () => now,
    );
  }

  /// Closes the database and builds new objects over the same file.
  Future<void> restart() async {
    await repository.dispose();
    await _open();
  }

  /// Captures a point one second after the previous one.
  Future<void> captureOne() async {
    now = now.add(const Duration(seconds: 1));
    await capture(
      GeoPoint(latitude: 23, longitude: 72, speed: 10, capturedAt: now),
    );
  }

  Future<void> dispose() async {
    await repository.dispose();
    await connectivity.dispose();
    await _directory.delete(recursive: true);
  }
}
