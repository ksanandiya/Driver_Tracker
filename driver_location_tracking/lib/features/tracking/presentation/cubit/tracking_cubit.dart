import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/geo_point.dart';
import '../../domain/entities/location_source_type.dart';
import '../../domain/services/tracking_service.dart';

part 'tracking_state.dart';

class TrackingCubit extends Cubit<TrackingState> {
  TrackingCubit(this._service)
      : super(TrackingState(isTracking: _service.isTracking)) {
    _points = _service.points.listen(
      (point) => emit(state.copyWith(lastPoint: point)),
    );
    _errors = _service.errors.listen(
      (error) => emit(
        state.copyWith(error: error, isTracking: _service.isTracking),
      ),
    );
  }

  final TrackingService _service;
  late final StreamSubscription<GeoPoint> _points;
  late final StreamSubscription<String> _errors;

  void selectSource(LocationSourceType source) {
    if (state.isTracking || state.isStarting) return;
    emit(state.copyWith(source: source));
  }

  Future<void> start() async {
    if (state.isTracking || state.isStarting) return;
    emit(state.copyWith(isStarting: true));
    await _service.start(state.source);
    if (isClosed) return;
    emit(
      state.copyWith(isStarting: false, isTracking: _service.isTracking),
    );
  }

  Future<void> stop() async {
    await _service.stop();
    if (!isClosed) emit(state.copyWith(isTracking: false));
  }

  @override
  Future<void> close() async {
    await _points.cancel();
    await _errors.cancel();
    return super.close();
  }
}
