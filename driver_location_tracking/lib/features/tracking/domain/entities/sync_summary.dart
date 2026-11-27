import 'package:equatable/equatable.dart';

/// Number of locally stored records in each state.
class SyncSummary extends Equatable {
  const SyncSummary({this.pending = 0, this.synced = 0, this.failed = 0});

  final int pending;
  final int synced;
  final int failed;

  @override
  List<Object?> get props => [pending, synced, failed];
}
