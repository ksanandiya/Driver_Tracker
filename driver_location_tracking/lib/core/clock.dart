/// Injectable time source so that retry timing is deterministic in tests.
typedef Clock = DateTime Function();

DateTime systemClock() => DateTime.now().toUtc();
