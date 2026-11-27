import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sync_cubit.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({required this.state, super.key});

  final SyncState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SyncCubit>();
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  state.isOnline ? Icons.cloud_done : Icons.cloud_off,
                  color: state.isOnline ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(state.isOnline ? 'Online' : 'Offline'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Pending: ${state.summary.pending}   '
              'Synced: ${state.summary.synced}   '
              'Failed: ${state.summary.failed}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Mock server: ${state.serverStored} stored, '
              '${state.duplicatesIgnored} duplicates ignored',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: state.isOnline ? cubit.syncNow : null,
                  child: const Text('Sync now'),
                ),
                OutlinedButton(
                  onPressed:
                      state.summary.failed > 0 ? cubit.retryFailed : null,
                  child: const Text('Retry failed'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
