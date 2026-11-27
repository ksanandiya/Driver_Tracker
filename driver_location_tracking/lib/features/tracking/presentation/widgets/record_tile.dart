import 'package:flutter/material.dart';

import '../../domain/entities/location_record.dart';

class RecordTile extends StatelessWidget {
  const RecordTile({required this.record, super.key});

  final LocationRecord record;

  @override
  Widget build(BuildContext context) {
    final point = record.point;
    final (icon, color) = switch (record.status) {
      SyncStatus.pending => (Icons.schedule, Colors.orange),
      SyncStatus.synced => (Icons.check_circle, Colors.green),
      SyncStatus.failed => (Icons.error, Colors.red),
    };
    final time = TimeOfDay.fromDateTime(point.capturedAt.toLocal());
    final shortId =
        record.id.length > 8 ? record.id.substring(0, 8) : record.id;

    return ListTile(
      dense: true,
      leading: Icon(icon, color: color),
      title: Text(
        '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}',
      ),
      subtitle: Text(
        [
          '${time.format(context)}  •  id $shortId',
          if (record.attempts > 0) 'failed attempts: ${record.attempts}',
          if (record.lastError != null) record.lastError!,
        ].join('\n'),
      ),
    );
  }
}
