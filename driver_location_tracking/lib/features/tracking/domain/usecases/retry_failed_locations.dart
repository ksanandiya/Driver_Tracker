import '../repositories/location_repository.dart';

/// Puts failed records back into the upload queue.
class RetryFailedLocations {
  const RetryFailedLocations(this._repository);

  final LocationRepository _repository;

  Future<void> call() => _repository.requeueFailed();
}
