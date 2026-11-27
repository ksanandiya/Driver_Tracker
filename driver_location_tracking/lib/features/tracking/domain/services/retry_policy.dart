/// Capped exponential backoff: base, 2x, 4x, 8x ... up to [maxDelay].
class RetryPolicy {
  const RetryPolicy({
    this.baseDelay = const Duration(seconds: 2),
    this.maxDelay = const Duration(seconds: 60),
    this.maxServerAttempts = 5,
  });

  final Duration baseDelay;
  final Duration maxDelay;

  /// Attempts after which a record that keeps getting server errors is parked
  /// as failed. Network errors never park a record.
  final int maxServerAttempts;

  /// Delay to wait after the failed attempt number [attempt] (starting at 1).
  Duration delayFor(int attempt) {
    final exponent = (attempt - 1).clamp(0, 20);
    final delay = baseDelay * (1 << exponent);
    return delay > maxDelay ? maxDelay : delay;
  }
}
