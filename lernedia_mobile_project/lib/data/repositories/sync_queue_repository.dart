class SyncQueueRecord {
  final int id;
  final String entityType;
  final int? entityId;
  final String operation;
  final String payload;
  final int? djangoUserId;
  final int retryCount;
  final String? lastError;

  const SyncQueueRecord({
    required this.id,
    required this.entityType,
    this.entityId,
    required this.operation,
    required this.payload,
    this.djangoUserId,
    required this.retryCount,
    this.lastError,
  });
}

abstract class SyncQueueRepository {
  Future<int> enqueue({
    required String entityType,
    int? entityId,
    required String operation,
    required String payload,
    int? djangoUserId,
  });

  Future<List<SyncQueueRecord>> getPending();
  Future<void> markAttempted(int id, String? error);
  Future<void> remove(int id);

  Future<void> setState(String key, String value);
  Future<String?> getState(String key);
  Future<void> clearAccountState();
  Future<void> clearAccountData(int djangoUserId);
  Future<void> prepareAccount(int djangoUserId);
}
