import '../../models/reading_history_entry.dart';

abstract class ReadingHistoryRepository {
  Future<int> startReading({
    required int djangoUserId,
    required String title,
    required String articleUrl,
    required String category,
  });

  Future<void> updateReading({
    required int localId,
    required int progress,
    required int durationSeconds,
  });

  Future<List<ReadingHistoryEntry>> getHistory(int djangoUserId);

  Future<void> setServerId(int localId, int serverId);
  Future<void> markSynced(int localId);
  Future<void> deleteEntry(int djangoUserId, int localOrServerId);
  Future<void> cacheServerHistory(
    int djangoUserId,
    ReadingHistoryEntry entry,
  );
}
