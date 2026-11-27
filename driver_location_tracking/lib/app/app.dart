import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/tracking/presentation/cubit/sync_cubit.dart';
import '../features/tracking/presentation/cubit/tracking_cubit.dart';
import '../features/tracking/presentation/pages/tracking_page.dart';
import 'dependencies.dart';

class DriverTrackerApp extends StatefulWidget {
  const DriverTrackerApp({required this.dependencies, super.key});

  final Dependencies dependencies;

  @override
  State<DriverTrackerApp> createState() => _DriverTrackerAppState();
}

class _DriverTrackerAppState extends State<DriverTrackerApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Connectivity events can be missed while suspended, so sync on resume.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.dependencies.syncCoordinator.syncNow()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => TrackingCubit(deps.trackingService)),
        BlocProvider(
          lazy: false,
          create: (_) => SyncCubit(
            getOverview: deps.getSyncOverview,
            retryFailed: deps.retryFailed,
            coordinator: deps.syncCoordinator,
            connectivity: deps.connectivity,
            demo: deps.demoControls,
          )..initialize(),
        ),
      ],
      child: MaterialApp(
        title: 'Driver Tracker',
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        home: const TrackingPage(),
      ),
    );
  }
}
