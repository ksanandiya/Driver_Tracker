part of 'sync_cubit.dart';

class SyncState extends Equatable {
  const SyncState({
    this.records = const [],
    this.summary = const SyncSummary(),
    this.isOnline = true,
    this.forcedOffline = false,
    this.serverMode = ServerMode.healthy,
    this.serverStored = 0,
    this.duplicatesIgnored = 0,
    this.error,
  });

  final List<LocationRecord> records;
  final SyncSummary summary;
  final bool isOnline;
  final bool forcedOffline;
  final ServerMode serverMode;
  final int serverStored;
  final int duplicatesIgnored;
  final String? error;

  /// [error] is cleared unless it is passed again.
  SyncState copyWith({
    List<LocationRecord>? records,
    SyncSummary? summary,
    bool? isOnline,
    bool? forcedOffline,
    ServerMode? serverMode,
    int? serverStored,
    int? duplicatesIgnored,
    String? error,
  }) =>
      SyncState(
        records: records ?? this.records,
        summary: summary ?? this.summary,
        isOnline: isOnline ?? this.isOnline,
        forcedOffline: forcedOffline ?? this.forcedOffline,
        serverMode: serverMode ?? this.serverMode,
        serverStored: serverStored ?? this.serverStored,
        duplicatesIgnored: duplicatesIgnored ?? this.duplicatesIgnored,
        error: error,
      );

  @override
  List<Object?> get props => [
        records,
        summary,
        isOnline,
        forcedOffline,
        serverMode,
        serverStored,
        duplicatesIgnored,
        error,
      ];
}
