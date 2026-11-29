# driver_location_tracking

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Background GPS Tracking

Background GPS tracking is not implemented yet. The current location stream
records points while the app process is active; platform declarations alone do
not keep it running after the app is minimized or terminated.

On Android, use a location foreground service with an ongoing notification and
the `location` foreground-service type. Request foreground location first, then
request background location separately when the user enables this feature.
Android may require the user to grant background access in Settings, and Doze
and battery-management policies can delay work. A force-stopped app will not
restart its service until the user opens it again.

On iOS, request Always authorization with clear purpose strings, enable the
location background mode, and configure Core Location background updates (for
example, `allowsBackgroundLocationUpdates`). Location can continue while the
screen is locked when authorization and system conditions permit. iOS may
throttle or stop updates; a system-terminated app can only be relaunched for
specific Core Location events, while a user force-quit prevents background
relaunch until the app is opened again.

On both platforms, persist points locally and treat background uploads as
best-effort. The operating system controls execution time and connectivity, so
the app must synchronize queued records when it next receives runtime.
