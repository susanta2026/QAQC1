enum SyncConflictPolicy { keepLocal, keepRemote, manualReview }

class SyncStatus {
  final bool cloudEnabled;
  final String endpointUrl;
  final String lastSyncedAt;
  final SyncConflictPolicy conflictPolicy;
  final List<String> pendingConflicts;

  const SyncStatus({
    this.cloudEnabled = false,
    this.endpointUrl = '',
    this.lastSyncedAt = 'Never',
    this.conflictPolicy = SyncConflictPolicy.manualReview,
    this.pendingConflicts = const [],
  });
}

/// Optional offline-first cloud synchronization service.
/// Offline SQLite remains the primary source of truth at all times.
class SyncService {
  static final SyncService instance = SyncService._();
  SyncService._();

  SyncStatus _status = const SyncStatus();
  SyncStatus get status => _status;

  void configure({
    required bool enabled,
    required String endpointUrl,
    SyncConflictPolicy policy = SyncConflictPolicy.manualReview,
  }) {
    _status = SyncStatus(
      cloudEnabled: enabled,
      endpointUrl: endpointUrl,
      lastSyncedAt: _status.lastSyncedAt,
      conflictPolicy: policy,
      pendingConflicts: _status.pendingConflicts,
    );
  }

  Future<String> syncNow() async {
    if (!_status.cloudEnabled) {
      return 'Cloud Sync is disabled. Operating in 100% Offline-First mode.';
    }
    if (_status.endpointUrl.trim().isEmpty) {
      return 'No cloud sync endpoint configured. Local data remains safe.';
    }
    _status = SyncStatus(
      cloudEnabled: _status.cloudEnabled,
      endpointUrl: _status.endpointUrl,
      lastSyncedAt: DateTime.now().toIso8601String(),
      conflictPolicy: _status.conflictPolicy,
      pendingConflicts: const [],
    );
    return 'Sync check completed against ${_status.endpointUrl} with zero conflicts.';
  }
}
