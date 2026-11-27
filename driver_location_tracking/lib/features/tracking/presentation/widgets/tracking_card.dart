import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/location_source_type.dart';
import '../cubit/tracking_cubit.dart';

class TrackingCard extends StatelessWidget {
  const TrackingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TrackingCubit, TrackingState>(
      builder: (context, state) {
        final point = state.lastPoint;
        final cubit = context.read<TrackingCubit>();
        return Card(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  state.isTracking ? 'Tracking' : 'Stopped',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                SegmentedButton<LocationSourceType>(
                  segments: const [
                    ButtonSegment(
                      value: LocationSourceType.simulated,
                      label: Text('Simulated'),
                    ),
                    ButtonSegment(
                      value: LocationSourceType.gps,
                      label: Text('Device GPS'),
                    ),
                  ],
                  selected: {state.source},
                  onSelectionChanged: state.isTracking || state.isStarting
                      ? null
                      : (selection) => cubit.selectSource(selection.single),
                ),
                const SizedBox(height: 8),
                Text(
                  point == null
                      ? 'Waiting for the first position'
                      : '${point.latitude.toStringAsFixed(5)}, '
                          '${point.longitude.toStringAsFixed(5)}  •  '
                          '${(point.speed * 3.6).toStringAsFixed(0)} km/h',
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: state.isStarting
                      ? null
                      : state.isTracking
                          ? cubit.stop
                          : cubit.start,
                  icon: Icon(
                    state.isTracking ? Icons.stop : Icons.play_arrow,
                  ),
                  label: Text(
                    state.isTracking ? 'Stop tracking' : 'Start tracking',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
