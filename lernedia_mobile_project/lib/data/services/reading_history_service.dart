import 'dart:async';
import 'dart:convert';

import '../../core/network/api_client.dart';
import '../../models/reading_history_entry.dart';
import '../../screens/authentication/services/auth_service.dart';
import '../repositories/reading_history_repository.dart';
import '../repositories/sqlite_reading_history_repository.dart';
import '../repositories/sqlite_sync_queue_repository.dart';
import '../repositories/sync_queue_repository.dart';

class ReadingHistoryService {
  static const Duration _timeout = Duration(seconds: 15);

  final ApiClient _apiClient;
  final ReadingHistoryRepository _repository;
  final SyncQueueRepository _syncQueueRepository;

  ReadingHistoryService({
    ApiClient? apiClient,
    ReadingHistoryRepository? repository,
    SyncQueueRepository? syncQueueRepository,
  })  : _apiClient = apiClient ?? ApiClient(),
        _repository = repository ?? SqliteReadingHistoryRepository(),
        _syncQueueRepository =
            syncQueueRepository ?? SqliteSyncQueueRepository();

  Future<int?> _getDjangoUserId() async {
    final cachedId =
        await _syncQueueRepository.getState('django_user_id');
    final parsedCachedId = int.tryParse(cachedId ?? '');

    if (parsedCachedId != null && parsedCachedId != 0) {
      return parsedCachedId;
    }

    final user = await AuthService.instance.currentUser();
    if (user == null || user.id == 0) return null;

    await _syncQueueRepository.setState(
      'django_user_id',
      user.id.toString(),
    );
    return user.id;
  }

  Future<int> startReading({
    required String title,
    required String articleUrl,
    required String category,
  }) async {
    if (articleUrl.trim().isEmpty) {
      throw Exception('This article does not have a valid URL.');
    }

    final djangoUserId = await _getDjangoUserId();
    if (djangoUserId == null) {
      throw Exception('You must be logged in to record reading history.');
    }

    final localId = await _repository.startReading(
      djangoUserId: djangoUserId,
      title: title,
      articleUrl: articleUrl,
      category: category,
    );

    final payload = {
      'title': title,
      'article_url': articleUrl,
      'category': category,
      'progress': 0,
      'duration_seconds': 0,
    };

    try {
      final response = await _apiClient
          .post('/api/articles/history/', body: payload)
          .timeout(_timeout);

      if (response.statusCode == 201) {
        final data = _apiClient.decodeResponse(response);
        final serverId = data['id'];

        if (serverId is int) {
          await _repository.setServerId(localId, serverId);
          await _repository.markSynced(localId);
          return serverId;
        }
      }

      await _syncQueueRepository.enqueue(
        entityType: 'reading_history',
        entityId: localId,
        operation: 'POST',
        payload: jsonEncode(payload),
      );
    } catch (_) {
      await _syncQueueRepository.enqueue(
        entityType: 'reading_history',
        entityId: localId,
        operation: 'POST',
        payload: jsonEncode(payload),
      );
    }

    return localId;
  }

  Future<void> updateReading({
    required int historyId,
    required int progress,
    required int durationSeconds,
  }) async {
    final safeProgress = progress.clamp(0, 100);
    final safeDuration = durationSeconds < 0 ? 0 : durationSeconds;

    await _repository.updateReading(
      localId: historyId,
      progress: safeProgress,
      durationSeconds: safeDuration,
    );

    final payload = {
      'progress': safeProgress,
      'duration_seconds': safeDuration,
    };

    try {
      final response = await _apiClient
          .patch('/api/articles/history/$historyId/', body: payload)
          .timeout(_timeout);

      if (response.statusCode == 200) {
        await _repository.markSynced(historyId);
        return;
      }

      await _syncQueueRepository.enqueue(
        entityType: 'reading_history',
        entityId: historyId,
        operation: 'PATCH',
        payload: jsonEncode(payload),
      );
    } catch (_) {
      await _syncQueueRepository.enqueue(
        entityType: 'reading_history',
        entityId: historyId,
        operation: 'PATCH',
        payload: jsonEncode(payload),
      );
    }
  }

  Future<List<ReadingHistoryEntry>> getHistory() async {
    final djangoUserId = await _getDjangoUserId();
    if (djangoUserId == null) return <ReadingHistoryEntry>[];

    final cachedHistory =
        await _repository.getHistory(djangoUserId);

    unawaited(_refreshFromServer(djangoUserId));
    return cachedHistory;
  }

  Future<void> _refreshFromServer(int djangoUserId) async {
    try {
      final response = await _apiClient
          .get('/api/articles/history/')
          .timeout(_timeout);

      if (response.statusCode != 200) return;

      final decoded = _apiClient.decodeResponse(response);
      final data = decoded['data'];
      if (data is! List) return;

      for (final item in data.whereType<Map>()) {
        await _repository.cacheServerHistory(
          djangoUserId,
          ReadingHistoryEntry.fromJson(
            Map<String, dynamic>.from(item),
          ),
        );
      }
    } catch (_) {
      // Local SQLite remains the fallback cache.
    }
  }

  Future<void> deleteEntry(int historyId) async {
    final djangoUserId = await _getDjangoUserId();
    if (djangoUserId == null) return;

    await _repository.deleteEntry(djangoUserId, historyId);

    try {
      final response = await _apiClient
          .delete('/api/articles/history/$historyId/')
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      }

      final payload = jsonEncode({
        'history_id': historyId,
        'server_id': historyId,
      });

      await _syncQueueRepository.enqueue(
        entityType: 'reading_history',
        entityId: historyId,
        operation: 'DELETE',
        payload: payload,
      );
    } catch (_) {
      final payload = jsonEncode({
        'history_id': historyId,
        'server_id': historyId,
      });

      await _syncQueueRepository.enqueue(
        entityType: 'reading_history',
        entityId: historyId,
        operation: 'DELETE',
        payload: payload,
      );
    }
  }
}
