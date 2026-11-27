import 'dart:async';

import '../../../../core/clock.dart';
import '../repositories/connectivity_monitor.dart';
import '../repositories/location_repository.dart';
import '../usecases/sync_pending_locations.dart';

/// Decides *when* to synchronise: at start-up, when connectivity returns, when
/// new data is captured and when a scheduled retry becomes due.
class SyncCoordinator {
  SyncCoordinator({
    required LocationRepository repository,
    required ConnectivityMonitor connectivity,
    required SyncPendingLocations syncPending,
    Clock clock = systemClock,
  })  : _repository = repository,
        _connectivity = connectivity,
        _syncPending = syncPending,
        _clock = clock;

  final LocationRepository _repository;
  final ConnectivityMonitor _connectivity;
  final SyncPendingLocations _syncPending;
  final Clock _clock;

  final _errors = StreamController<String>.broadcast();
  StreamSubscription<bool>? _subscription;
  Timer? _retryTimer;
  bool _disposed = false;

  /// Unexpected errors, for example a failing local database.
  Stream<String> get errors => _errors.stream;

  Future<void> start() async {
    _subscription ??= _connectivity.onStatusChange.listen((online) {
      if (online) {
        unawaited(syncNow());
      } else {
        _retryTimer?.cancel();
      }
    });
    // Picks up records left over from a previous app session.
    await syncNow();
  }

  /// Ignores pending backoff delays. Used on start-up, reconnect, app resume
  /// and manual "sync now".
  Future<void> syncNow() => _guard(() async {
        await _repository.clearBackoff();
        await _syncPending();
      });

  /// Syncs due records while respecting backoff. Used after a new capture.
  Future<void> requestSync() => _guard(_syncPending.call);

  Future<void> _guard(Future<void> Function() action) async {
    if (_disposed) return;
    try {
      await action();
      await _scheduleNextRetry();
    } catch (error) {
      if (!_disposed) _errors.add('Sync failed: $error');
    }
  }

  Future<void> _scheduleNextRetry() async {
    final next = await _repository.getNextRetryAt();
    final online = await _connectivity.isOnline;
    _retryTimer?.cancel();
    if (_disposed || next == null || !online) return;

    final wait = next.difference(_clock());
    _retryTimer = Timer(
      wait.isNegative ? Duration.zero : wait,
      () => unawaited(requestSync()),
    );
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    await _subscription?.cancel();
    await _errors.close();
  }
}
