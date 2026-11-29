import 'package:driver_location_tracking/features/tracking/domain/entities/location_record.dart';
import 'package:driver_location_tracking/features/tracking/domain/repositories/demo_controls.dart';
import 'package:driver_location_tracking/features/tracking/domain/services/sync_coordinator.dart';
import 'package:driver_location_tracking/features/tracking/domain/usecases/get_sync_overview.dart';
import 'package:driver_location_tracking/features/tracking/domain/usecases/retry_failed_locations.dart';
import 'package:driver_location_tracking/features/tracking/presentation/cubit/sync_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_harness.dart';

void main() {
  test('synchronises automatically when connectivity returns', () async {
    final h = await TestHarness.create();
    final coordinator = SyncCoordinator(
      repository: h.repository,
      connectivity: h.connectivity,
      syncPending: h.sync,
      clock: () => h.now,
    );
    addTearDown(() async {
      await coordinator.dispose();
      await h.dispose();
    });

    h.connectivity.online = false;
    await h.captureOne();
    await coordinator.start();
    expect(h.server.requestCount, 0);

    final allSynced = expectLater(
      h.repository.changes.asyncMap((_) => h.repository.getSummary()),
      emitsThrough(
        predicate((dynamic s) => s.synced == 1 && s.pending == 0),
      ),
    );
    h.connectivity.change(true);
    await allSynced;

    expect(h.server.records, hasLength(1));
  });

  test('retries failed records when connectivity returns', () async {
    final h = await TestHarness.create();
    final coordinator = SyncCoordinator(
      repository: h.repository,
      connectivity: h.connectivity,
      syncPending: h.sync,
      clock: () => h.now,
    );
    addTearDown(() async {
      await coordinator.dispose();
      await h.dispose();
    });

    await h.captureOne();
    h.server.mode = ServerMode.unavailable;
    for (var attempt = 0; attempt < 3; attempt++) {
      await h.sync();
      h.now = h.now.add(const Duration(minutes: 5));
    }
    expect((await h.repository.getSummary()).failed, 1);

    h.connectivity.online = false;
    h.server.mode = ServerMode.healthy;
    await coordinator.start();
    expect((await h.repository.getRecent()).single.status, SyncStatus.pending);

    final allSynced = expectLater(
      h.repository.changes.asyncMap((_) => h.repository.getSummary()),
      emitsThrough(predicate((dynamic summary) => summary.synced == 1)),
    );
    h.connectivity.change(true);
    await allSynced;

    expect((await h.repository.getSummary()).failed, 0);
    expect(h.server.records, hasLength(1));
  });

  test('syncs records when simulated offline mode is turned off', () async {
    final h = await TestHarness.create();
    final coordinator = SyncCoordinator(
      repository: h.repository,
      connectivity: h.connectivity,
      syncPending: h.sync,
      clock: () => h.now,
    );
    final demo = _HarnessDemoControls(h.connectivity);
    final cubit = SyncCubit(
      getOverview: GetSyncOverview(h.repository),
      retryFailed: RetryFailedLocations(h.repository),
      coordinator: coordinator,
      connectivity: h.connectivity,
      demo: demo,
    );
    addTearDown(() async {
      await cubit.close();
      await coordinator.dispose();
      await h.dispose();
    });

    h.connectivity.online = false;
    demo.setForcedOffline(true);
    await cubit.initialize();
    await h.captureOne();

    final synced = expectLater(
      h.repository.changes.asyncMap((_) => h.repository.getSummary()),
      emitsThrough(predicate((dynamic summary) => summary.synced == 1)),
    );
    cubit.setForcedOffline(false);
    await synced;

    expect((await h.repository.getSummary()).pending, 0);
    expect(h.server.records, hasLength(1));
  });

  test('retry failed action uploads a parked record', () async {
    final h = await TestHarness.create();
    final coordinator = SyncCoordinator(
      repository: h.repository,
      connectivity: h.connectivity,
      syncPending: h.sync,
      clock: () => h.now,
    );
    final cubit = SyncCubit(
      getOverview: GetSyncOverview(h.repository),
      retryFailed: RetryFailedLocations(h.repository),
      coordinator: coordinator,
      connectivity: h.connectivity,
      demo: _HarnessDemoControls(h.connectivity),
    );
    addTearDown(() async {
      await cubit.close();
      await coordinator.dispose();
      await h.dispose();
    });

    await h.captureOne();
    h.server.mode = ServerMode.rejecting;
    await h.sync();
    expect((await h.repository.getSummary()).failed, 1);

    h.server.mode = ServerMode.healthy;
    await cubit.retryFailed();

    expect((await h.repository.getSummary()).failed, 0);
    expect((await h.repository.getSummary()).synced, 1);
  });
}

class _HarnessDemoControls implements DemoControls {
  _HarnessDemoControls(this.connectivity);

  final FakeConnectivity connectivity;
  bool _forcedOffline = false;

  @override
  bool get forcedOffline => _forcedOffline;

  @override
  ServerMode get serverMode => ServerMode.healthy;

  @override
  ServerStats get serverStats => const ServerStats();

  @override
  void setForcedOffline(bool value) {
    _forcedOffline = value;
    connectivity.online = !value;
  }

  @override
  void setServerMode(ServerMode mode) {}
}
