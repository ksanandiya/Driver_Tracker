import 'package:driver_tracker/features/tracking/domain/services/sync_coordinator.dart';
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
}
