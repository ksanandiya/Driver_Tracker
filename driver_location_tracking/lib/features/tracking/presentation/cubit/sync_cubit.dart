import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/location_record.dart';
import '../../domain/entities/sync_summary.dart';
import '../../domain/repositories/connectivity_monitor.dart';
import '../../domain/repositories/demo_controls.dart';
import '../../domain/services/sync_coordinator.dart';
import '../../domain/usecases/get_sync_overview.dart';
import '../../domain/usecases/retry_failed_locations.dart';

part 'sync_state.dart';

class SyncCubit extends Cubit<SyncState> {
  SyncCubit({
    required this._getOverview,
    required RetryFailedLocations retryFailed,
    required this._coordinator,
    required this._connectivity,
    required this._demo,
  })  : _retryFailed = retryFailed,
        super(const SyncState());

  final GetSyncOverview _getOverview;
  final RetryFailedLocations _retryFailed;
  final SyncCoordinator _coordinator;
  final ConnectivityMonitor _connectivity;
  final DemoControls _demo;
  final _subscriptions = <StreamSubscription<Object?>>[];

  Future<void> initialize() async {
    _subscriptions.addAll([
      _getOverview.changes.listen((_) => unawaited(_refresh())),
      _connectivity.onStatusChange.listen((online) {
        emit(state.copyWith(isOnline: online));
      }),
      _coordinator.errors.listen((e) => emit(state.copyWith(error: e))),
    ]);
    final online = await _connectivity.isOnline;
    if (isClosed) return;
    emit(state.copyWith(isOnline: online));
    await _refresh();
    await _coordinator.start();
  }

  Future<void> syncNow() => _coordinator.syncNow();

  Future<void> retryFailed() async {
    await _retryFailed();
    await _coordinator.syncNow();
  }

  void setForcedOffline(bool value) {
    _demo.setForcedOffline(value);
    emit(
      state.copyWith(
        forcedOffline: value,
        isOnline: value ? false : state.isOnline,
      ),
    );
    if (!value) unawaited(_syncAfterOfflineOverride());
  }

  void setServerMode(ServerMode mode) {
    _demo.setServerMode(mode);
    emit(state.copyWith(serverMode: mode));
  }

  Future<void> _refresh() async {
    try {
      final overview = await _getOverview();
      if (isClosed) return;
      final stats = _demo.serverStats;
      emit(
        state.copyWith(
          records: overview.recent,
          summary: overview.summary,
          serverStored: stats.stored,
          duplicatesIgnored: stats.duplicatesIgnored,
        ),
      );
    } catch (error) {
      if (!isClosed) emit(state.copyWith(error: 'Could not load data: $error'));
    }
  }

  Future<void> _syncAfterOfflineOverride() async {
    try {
      final online = await _connectivity.isOnline;
      if (isClosed) return;
      emit(state.copyWith(isOnline: online));
      if (online) await _coordinator.syncNow();
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(error: 'Could not check connectivity: $error'));
      }
    }
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
