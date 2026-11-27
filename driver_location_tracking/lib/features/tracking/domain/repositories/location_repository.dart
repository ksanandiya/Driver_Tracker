import '../entities/location_record.dart';
import '../entities/sync_summary.dart';

/// Durable store of captured locations (the offline queue).
abstract interface class LocationRepository {
  /// Emits after every modification of the stored data.
  Stream<void> get changes;

  /// Stores a record. Saving an id that already exists has no effect.
  Future<void> save(LocationRecord record);

  /// Pending records whose retry time has arrived, oldest first.
  Future<List<LocationRecord>> getDue(DateTime now, {int limit = 50});

  /// Most recently captured records, newest first.
  Future<List<LocationRecord>> getRecent({int limit = 50});

  Future<SyncSummary> getSummary();

  /// Earliest scheduled retry among pending records, if any.
  Future<DateTime?> getNextRetryAt();

  Future<void> markSynced(String id);

  Future<void> scheduleRetry(
    String id, {
    required int attempts,
    required DateTime nextAttemptAt,
    required String error,
  });

  Future<void> markFailed(
    String id, {
    required int attempts,
    required String error,
  });

  /// Makes all pending records due immediately.
  Future<void> clearBackoff();

  /// Moves failed records back to the queue with a fresh retry budget.
  Future<void> requeueFailed();
}
