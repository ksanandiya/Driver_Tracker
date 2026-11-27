import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/demo_controls.dart';
import '../cubit/sync_cubit.dart';

class DemoControlsCard extends StatelessWidget {
  const DemoControlsCard({required this.state, super.key});

  final SyncState state;

  static const _labels = {
    ServerMode.healthy: 'Healthy',
    ServerMode.unavailable: 'Down (503)',
    ServerMode.lostAck: 'Lost response',
    ServerMode.rejecting: 'Reject (422)',
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SyncCubit>();
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: const Text('Simulate offline'),
              value: state.forcedOffline,
              onChanged: cubit.setForcedOffline,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Mock server behaviour'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final mode in ServerMode.values)
                    ChoiceChip(
                      label: Text(_labels[mode]!),
                      selected: state.serverMode == mode,
                      onSelected: (_) => cubit.setServerMode(mode),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
