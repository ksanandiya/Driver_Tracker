/// Location updates cannot be started, for example because permission was
/// denied. [message] is shown to the user.
class LocationAccessException implements Exception {
  const LocationAccessException(this.message);

  final String message;

  @override
  String toString() => message;
}
