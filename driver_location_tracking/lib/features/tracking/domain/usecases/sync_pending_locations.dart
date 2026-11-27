import '../../../../core/clock.dart';
import '../entities/location_record.dart';
import '../entities/upload_exception.dart';
import '../repositories/connectivity_monitor.dart';
import '../repositories/location_repository.dart';
import '../repositories/location_uploader.dart';
import '../services/retry_policy.dart';

/// Uploads all due records, oldest first.
///
/// Only one run is active at a time, so a record is never uploaded by two runs
/// in parallel. A call made during a run joins it and requests one more pass.
class SyncPendingLocations {
  SyncPendingLocations({
    required LocationRepository repository,
    required LocationUploader uploader,
    required ConnectivityMonitor connectivity,
    this.retryPolicy = const RetryPolicy(),
    Clock clock = systemClock,
  })  : _repository = repository,
        _uploader = uploader,
        _connectivity = connectivity,
        _clock = clock;

  final LocationRepository _repository;
  final LocationUploader _uploader;
  final ConnectivityMonitor _connectivity;
  final RetryPolicy retryPolicy;
  final Clock _clock;

  Future<void>? _inFlight;
  bool _runAgain = false;

  Future<void> call() {
    final running = _inFlight;
    if (running != null) {
      _runAgain = true;
      return running;
    }
    return _inFlight = _run();
  }

  Future<void> _run() async {
    try {
      bool reachable;
      do {
        _runAgain = false;
        reachable = await _drain();
      } while (reachable && _runAgain);
    } finally {
      _inFlight = null;
    }
  }

  /// Returns `false` when the server is unreachable.
  Future<bool> _drain() async {
    final attempted = <String>{};
    while (await _connectivity.isOnline) {
      final due = await _repository.getDue(_clock());
      final batch = due.where((r) => !attempted.contains(r.id)).toList();
      if (batch.isEmpty) return true;

      for (final record in batch) {
        if (!await _connectivity.isOnline) return true;
        attempted.add(record.id);
        // Stop on network errors: the remaining uploads would fail as well.
        if (!await _upload(record)) return false;
      }
    }
    return true;
  }

  /// Returns `false` when the server is unreachable.
  Future<bool> _upload(LocationRecord record) async {
    try {
      await _uploader.upload(record);
    } on UploadException catch (error) {
      await _handleFailure(record, error);
      return error.type != UploadFailureType.network;
    }
    // If the app dies before this write, the record is sent again with the same
    // id and the server recognises it as a duplicate.
    await _repository.markSynced(record.id);
    return true;
  }

  Future<void> _handleFailure(
    LocationRecord record,
    UploadException error,
  ) async {
    final attempts = record.attempts + 1;
    final exhausted = error.type == UploadFailureType.server &&
        attempts >= retryPolicy.maxServerAttempts;

    if (error.type == UploadFailureType.rejected || exhausted) {
      await _repository.markFailed(
        record.id,
        attempts: attempts,
        error: error.toString(),
      );
    } else {
      await _repository.scheduleRetry(
        record.id,
        attempts: attempts,
        nextAttemptAt: _clock().add(retryPolicy.delayFor(attempts)),
        error: error.toString(),
      );
    }
  }
}
