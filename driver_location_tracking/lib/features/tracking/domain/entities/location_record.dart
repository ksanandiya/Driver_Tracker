import 'package:equatable/equatable.dart';

import 'geo_point.dart';

enum SyncStatus {
  /// Waiting to be uploaded (first time or scheduled retry).
  pending,

  /// Acknowledged by the server.
  synced,

  /// Rejected or retries exhausted. Kept locally for manual retry.
  failed,
}

/// A captured location together with its synchronisation state.
class LocationRecord extends Equatable {
  const LocationRecord({
    required this.id,
    required this.driverId,
    required this.point,
    this.status = SyncStatus.pending,
    this.attempts = 0,
    this.nextAttemptAt,
    this.lastError,
  });

  /// Generated once at capture time and never changed. It is the idempotency
  /// key for every upload attempt of this record.
  final String id;
  final String driverId;
  final GeoPoint point;
  final SyncStatus status;
  final int attempts;

  /// Earliest time of the next upload attempt. `null` means "now".
  final DateTime? nextAttemptAt;
  final String? lastError;

  @override
  List<Object?> get props =>
      [id, driverId, point, status, attempts, nextAttemptAt, lastError];
}
