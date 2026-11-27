import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sync_cubit.dart';
import '../cubit/tracking_cubit.dart';
import '../widgets/demo_controls_card.dart';
import '../widgets/record_tile.dart';
import '../widgets/summary_card.dart';
import '../widgets/tracking_card.dart';

class TrackingPage extends StatelessWidget {
  const TrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<TrackingCubit, TrackingState>(
          listenWhen: (a, b) => a.error != b.error && b.error != null,
          listener: (context, state) => _showError(context, state.error!),
        ),
        BlocListener<SyncCubit, SyncState>(
          listenWhen: (a, b) => a.error != b.error && b.error != null,
          listener: (context, state) => _showError(context, state.error!),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Driver Tracker')),
        body: BlocBuilder<SyncCubit, SyncState>(
          builder: (context, state) => CustomScrollView(
            slivers: [
              SliverList.list(
                children: [
                  const TrackingCard(),
                  SummaryCard(state: state),
                  DemoControlsCard(state: state),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      state.records.isEmpty
                          ? 'No records yet. Press Start tracking.'
                          : 'Latest records',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              SliverList.builder(
                itemCount: state.records.length,
                itemBuilder: (_, i) => RecordTile(record: state.records[i]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
