import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../core/network/api_client.dart';
import '../../models/artilce.dart';
import '../../models/reading_history_entry.dart';
import '../databases/app_database.dart';
import '../repositories/sqlite_sync_queue_repository.dart';
import '../repositories/sqlite_topic_repository.dart';
import '../repositories/sync_queue_repository.dart';
import '../repositories/sqlite_quiz_attempt_repository.dart';

class SyncService {
  SyncService._();

  static final SyncService instance = SyncService._();

  final ApiClient _apiClient = ApiClient();
  final SyncQueueRepository _queue = SqliteSyncQueueRepository();
  final SqliteTopicRepository _topics = SqliteTopicRepository();

  bool _syncing = false;

  Future<void> syncAll() async {
    if (_syncing) return;

    _syncing = true;
    try {
      final token = await _apiClient.getToken();
      if (token == null || token.isEmpty) return;

      await _refreshTopics();
      await _refreshSavedArticles();
      await _refreshReadingHistory();
      await _refreshQuizHistory();
      await processQueue();
    } finally {
      _syncing = false;
    }
  }

  Future<void> processQueue() async {
    final currentUserId = int.tryParse(
      await _queue.getState('django_user_id') ?? '',
    );
    final pending = await _queue.getPending();

    for (final item in pending) {
      if (item.djangoUserId != null &&
          currentUserId != null &&
          item.djangoUserId != currentUserId) {
        continue;
      }

      try {
        final payload =
            jsonDecode(item.payload) as Map<String, dynamic>;

        switch (item.entityType) {
          case 'user_topics':
            await _syncUserTopics(payload);
            break;
          case 'saved_article':
            await _syncSavedArticle(item, payload);
            break;
          case 'reading_history':
            await _syncReadingHistory(item, payload);
            break;
          case 'quiz_attempt':
            await _syncQuizAttempt(item, payload);
            break;
          default:
            await _queue.remove(item.id);
            continue;
        }

        await _queue.remove(item.id);
      } catch (error) {
        await _queue.markAttempted(item.id, error.toString());
      }
    }
  }

  Future<void> _syncUserTopics(Map<String, dynamic> payload) async {
    final response = await _apiClient.put(
      '/api/articles/my-topics/',
      body: payload,
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(_apiClient.errorMessage(response));
    }
  }

  Future<void> _syncSavedArticle(
    dynamic item,
    Map<String, dynamic> payload,
  ) async {
    if (item.operation == 'DELETE') {
      final serverId = payload['server_id'] as int?;
      if (serverId == null) {
        final db = await AppDatabase.instance.db;
        final row = await db.query(
          'saved_articles',
          columns: ['server_id'],
          where: 'id = ?',
          whereArgs: [item.entityId],
          limit: 1,
        );
        if (row.isNotEmpty) {
          final resolvedId = row.first['server_id'];
          if (resolvedId is int) {
            await _deleteSavedArticle(resolvedId);
            await _removeDeletedSavedArticle(item.entityId);
            return;
          }
        }
        return;
      }

      await _deleteSavedArticle(serverId);
      await _removeDeletedSavedArticle(item.entityId);
      return;
    }

    final response = await _apiClient
        .post('/api/articles/saved/', body: payload)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_apiClient.errorMessage(response));
    }

    final data = _apiClient.decodeResponse(response);
    final serverId = data['id'];
    final db = await AppDatabase.instance.db;

    await db.update(
      'saved_articles',
      {
        'server_id': serverId is int ? serverId : null,
        'dirty': 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [item.entityId],
    );
  }

  Future<void> _deleteSavedArticle(int serverId) async {
    final response = await _apiClient
        .delete('/api/articles/saved/$serverId/')
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(_apiClient.errorMessage(response));
    }
  }

  Future<void> _removeDeletedSavedArticle(int? localId) async {
    if (localId == null) return;

    final db = await AppDatabase.instance.db;
    await db.delete(
      'saved_articles',
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  Future<void> _syncReadingHistory(
    dynamic item,
    Map<String, dynamic> payload,
  ) async {
    final db = await AppDatabase.instance.db;

    final row = await db.query(
      'reading_history',
      columns: ['server_id'],
      where: 'id = ?',
      whereArgs: [item.entityId],
      limit: 1,
    );

    final serverId = row.isEmpty ? null : row.first['server_id'];

    if (item.operation == 'POST') {
      final response = await _apiClient
          .post('/api/articles/history/', body: payload)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 201) {
        throw Exception(_apiClient.errorMessage(response));
      }

      final data = _apiClient.decodeResponse(response);
      final createdId = data['id'];

      if (createdId is int) {
        await db.update(
          'reading_history',
          {
            'server_id': createdId,
            'dirty': 0,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [item.entityId],
        );
      }
    } else if (item.operation == 'PATCH' && serverId is int) {
      final response = await _apiClient
          .patch('/api/articles/history/$serverId/', body: payload)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception(_apiClient.errorMessage(response));
      }

      await db.update(
        'reading_history',
        {'dirty': 0},
        where: 'id = ?',
        whereArgs: [item.entityId],
      );
    } else if (item.operation == 'DELETE') {
      final resolvedServerId =
          payload['server_id'] is int ? payload['server_id'] as int : serverId;

      if (resolvedServerId is int) {
        final response = await _apiClient
            .delete('/api/articles/history/$resolvedServerId/')
            .timeout(const Duration(seconds: 15));

        if (response.statusCode != 200 && response.statusCode != 204) {
          throw Exception(_apiClient.errorMessage(response));
        }

        await db.delete(
          'reading_history',
          where: 'id = ? OR server_id = ?',
          whereArgs: [item.entityId, resolvedServerId],
        );
      }
    }
  }

  Future<void> _syncQuizAttempt(
    dynamic item,
    Map<String, dynamic> payload,
  ) async {
    final response = await _apiClient
        .post('/api/quizzes/submit/', body: payload)
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 201) {
      throw Exception(_apiClient.errorMessage(response));
    }

    final data = _apiClient.decodeResponse(response);
    final attemptId = data['attempt_id'];
    final db = await AppDatabase.instance.db;

    await db.update(
      'quiz_attempts',
      {
        'server_id': attemptId is int ? attemptId : null,
        'score': (data['score'] as num?)?.toInt() ?? 0,
        'total_questions':
            (data['total_questions'] as num?)?.toInt() ?? 0,
        'dirty': 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [item.entityId],
    );
  }

  Future<void> _refreshTopics() async {
    try {
      final response = await _apiClient
          .get('/api/articles/topics/', authenticated: false)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return;

      final data = _apiClient.decodeResponse(response)['data'];
      if (data is! List) return;

      await _topics.replaceTopics(
        data
            .whereType<Map>()
            .map((topic) => Map<String, dynamic>.from(topic))
            .toList(),
      );
    } catch (_) {
      // Cache remains available offline.
    }
  }

  Future<void> _refreshSavedArticles() async {
    try {
      final response = await _apiClient
          .get('/api/articles/saved/')
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return;

      final userId = int.tryParse(
        await _queue.getState('django_user_id') ?? '',
      );
      if (userId == null) return;

      final data = _apiClient.decodeResponse(response)['data'];
      if (data is! List) return;

      for (final item in data.whereType<Map>()) {
        final article = Article.fromSavedJson(
          Map<String, dynamic>.from(item),
        );

        final db = await AppDatabase.instance.db;
        final existing = await db.query(
          'saved_articles',
          columns: ['dirty'],
          where: 'django_user_id = ? AND article_url = ?',
          whereArgs: [userId, article.articleUrl],
          limit: 1,
        );

        if (existing.isNotEmpty && existing.first['dirty'] == 1) {
          continue;
        }

        await db.insert(
          'saved_articles',
          {
            'django_user_id': userId,
            'server_id': article.savedId,
            'title': article.title,
            'summary': article.summary,
            'image_url': article.imageUrl,
            'article_url': article.articleUrl,
            'category': article.category,
            'is_deleted': 0,
            'dirty': 0,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    } catch (_) {
      // Cache remains available offline.
    }
  }

  Future<void> _refreshReadingHistory() async {
    try {
      final response = await _apiClient
          .get('/api/articles/history/')
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return;

      final userId = int.tryParse(
        await _queue.getState('django_user_id') ?? '',
      );
      if (userId == null) return;

      final data = _apiClient.decodeResponse(response)['data'];
      if (data is! List) return;

      for (final item in data.whereType<Map>()) {
        final entry = ReadingHistoryEntry.fromJson(
          Map<String, dynamic>.from(item),
        );

        final db = await AppDatabase.instance.db;
        final existing = await db.query(
          'reading_history',
          columns: ['dirty'],
          where: 'django_user_id = ? AND article_url = ?',
          whereArgs: [userId, entry.articleUrl],
          limit: 1,
        );

        if (existing.isNotEmpty && existing.first['dirty'] == 1) {
          continue;
        }

        await db.insert(
          'reading_history',
          {
            'django_user_id': userId,
            'server_id': entry.id,
            'title': entry.title,
            'article_url': entry.articleUrl,
            'category': entry.category,
            'progress': entry.progress,
            'duration_seconds': entry.durationSeconds,
            'read_at': (entry.readAt ?? DateTime.now())
                .toUtc()
                .toIso8601String(),
            'dirty': 0,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    } catch (_) {
      // Cache remains available offline.
    }
  }

  Future<void> _refreshQuizHistory() async {
    try {
      final response = await _apiClient
          .get('/api/quizzes/history/')
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) return;

      final decoded = _apiClient.decodeResponse(response);
      final data = decoded['data'] is List
          ? decoded['data'] as List
          : decoded;

      if (data is! List) return;

      final userId = int.tryParse(
        await _queue.getState('django_user_id') ?? '',
      );
      if (userId == null) return;

      final quizRepository = SqliteQuizAttemptRepository();

      for (final item in data.whereType<Map>()) {
        await quizRepository.cacheServerAttempt(
          userId,
          Map<String, dynamic>.from(item),
        );
      }
    } catch (_) {
      // Cache remains available offline.
    }
  }
}
