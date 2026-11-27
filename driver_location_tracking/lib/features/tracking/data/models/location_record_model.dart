import '../../domain/entities/geo_point.dart';
import '../../domain/entities/location_record.dart';

/// Mapping between the entity and its database and JSON representations.
abstract final class LocationRecordModel {
  static Map<String, Object?> toRow(LocationRecord r) => {
        'id': r.id,
        'driver_id': r.driverId,
        'latitude': r.point.latitude,
        'longitude': r.point.longitude,
        'speed': r.point.speed,
        'captured_at': r.point.capturedAt.millisecondsSinceEpoch,
        'status': r.status.name,
        'attempts': r.attempts,
        'next_attempt_at': r.nextAttemptAt?.millisecondsSinceEpoch,
        'last_error': r.lastError,
      };

  static LocationRecord fromRow(Map<String, Object?> row) {
    final nextAttempt = row['next_attempt_at'] as int?;
    return LocationRecord(
      id: row['id']! as String,
      driverId: row['driver_id']! as String,
      point: GeoPoint(
        latitude: (row['latitude']! as num).toDouble(),
        longitude: (row['longitude']! as num).toDouble(),
        speed: (row['speed']! as num).toDouble(),
        capturedAt: dateFromMillis(row['captured_at']! as int),
      ),
      status: SyncStatus.values.byName(row['status']! as String),
      attempts: row['attempts']! as int,
      nextAttemptAt: nextAttempt == null ? null : dateFromMillis(nextAttempt),
      lastError: row['last_error'] as String?,
    );
  }

  /// Request body. Sync bookkeeping stays on the device.
  static Map<String, Object?> toJson(LocationRecord r) => {
        'id': r.id,
        'driverId': r.driverId,
        'latitude': r.point.latitude,
        'longitude': r.point.longitude,
        'speed': r.point.speed,
        'capturedAt': r.point.capturedAt.toUtc().toIso8601String(),
      };

  static DateTime dateFromMillis(int millis) =>
      DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
}
