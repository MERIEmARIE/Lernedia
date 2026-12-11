import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_client.dart';
import '../../models/user_preferences.dart';
import '../../screens/authentication/services/auth_service.dart';
import '../repositories/sqlite_sync_queue_repository.dart';
import '../repositories/sqlite_topic_repository.dart';
import '../repositories/sync_queue_repository.dart';
import '../repositories/topic_repository.dart';

class LocalStorageService {
  static const String _topicsKey = 'selected_topics';
  static const Duration _timeout = Duration(seconds: 15);
  static const Duration _refreshTimeout = Duration(seconds: 3);

  final ApiClient _apiClient;
  final TopicRepository _topicRepository;
  final SyncQueueRepository _syncQueueRepository;

  LocalStorageService({
    ApiClient? apiClient,
    TopicRepository? topicRepository,
    SyncQueueRepository? syncQueueRepository,
  })  : _apiClient = apiClient ?? ApiClient(),
        _topicRepository =
            topicRepository ?? SqliteTopicRepository(),
        _syncQueueRepository =
            syncQueueRepository ?? SqliteSyncQueueRepository();

  Future<void> saveUserPreferences(UserPreferences preferences) async {
    if (preferences.selectedTopics.length > 3) {
      throw Exception('You can select a maximum of 3 topics.');
    }

    var djangoUserId = int.tryParse(
      await _syncQueueRepository.getState('django_user_id') ?? '',
    );

    if (djangoUserId == null || djangoUserId == 0) {
      final user = await AuthService.instance.currentUser();
      if (user == null || user.id == 0) {
        throw Exception('You must be logged in to save topics.');
      }
      djangoUserId = user.id;
      await _syncQueueRepository.setState(
        'django_user_id',
        djangoUserId.toString(),
      );
    }

    final cachedTopics = await _topicRepository.getTopics();
    final topicIdsByName = {
      for (final topic in cachedTopics) topic.name: topic.id,
    };

    final selectedIds = <int>[];
    for (final name in preferences.selectedTopics) {
      final id = topicIdsByName[name];
      if (id == null) {
        throw Exception('Unknown topic: $name');
      }
      selectedIds.add(id);
    }

    await _topicRepository.replaceSelectedTopics(djangoUserId, selectedIds);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_topicsKey, preferences.selectedTopics);

    unawaited(
      _syncSelectedTopicsToServer(
        djangoUserId,
        preferences.selectedTopics,
        selectedIds,
      ),
    );
  }

  Future<void> _syncSelectedTopicsToServer(
    int djangoUserId,
    List<String> topicNames,
    List<int> fallbackTopicIds,
  ) async {
    var topicIds = fallbackTopicIds;

    try {
      final topicsResponse = await _apiClient
          .get('/api/articles/topics/', authenticated: false)
          .timeout(_timeout);

      if (topicsResponse.statusCode == 200) {
        final decoded = _apiClient.decodeResponse(topicsResponse);
        final topicsData = decoded['data'];

        if (topicsData is List) {
          final topicMaps = topicsData
              .whereType<Map>()
              .map((topic) => Map<String, dynamic>.from(topic))
              .toList();

          await _topicRepository.replaceTopics(topicMaps);

          final topicIdsByName = <String, int>{};
          for (final item in topicMaps) {
            if (item['name'] is String && item['id'] is int) {
              topicIdsByName[item['name'] as String] = item['id'] as int;
            }
          }

          final serverTopicIds = <int>[];
          for (final name in topicNames) {
            final id = topicIdsByName[name];
            if (id != null) serverTopicIds.add(id);
          }

          if (serverTopicIds.length == topicNames.length) {
            topicIds = serverTopicIds;
            await _topicRepository.replaceSelectedTopics(
              djangoUserId,
              topicIds,
            );
          }
        }
      }

      final response = await _apiClient
          .put('/api/articles/my-topics/', body: {'topic_ids': topicIds})
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw Exception(_apiClient.errorMessage(response));
      }
    } catch (_) {
      await _syncQueueRepository.enqueue(
        entityType: 'user_topics',
        operation: 'PUT',
        payload: jsonEncode({'topic_ids': topicIds}),
      );
    }
  }

  Future<UserPreferences> getUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    unawaited(_refreshUserTopicsIfAuthenticated(prefs));

    final djangoUserIdString =
        await _syncQueueRepository.getState('django_user_id');
    final djangoUserId = int.tryParse(djangoUserIdString ?? '');

    if (djangoUserId != null && djangoUserId != 0) {
      final sqliteTopics =
          await _topicRepository.getSelectedTopics(djangoUserId);

      if (sqliteTopics.isNotEmpty) {
        await prefs.setStringList(_topicsKey, sqliteTopics);
      }
    }

    final selectedTopics = prefs.getStringList(_topicsKey) ?? [];
    return UserPreferences(selectedTopics: selectedTopics);
  }

  Future<void> _refreshUserTopicsIfAuthenticated(
    SharedPreferences preferences,
  ) async {
    final djangoUserIdString =
        await _syncQueueRepository.getState('django_user_id');
    final djangoUserId = int.tryParse(djangoUserIdString ?? '');

    if (djangoUserId == null || djangoUserId == 0) {
      return;
    }

    final sqliteTopics =
        await _topicRepository.getSelectedTopics(djangoUserId);

    if (sqliteTopics.isNotEmpty) {
      await preferences.setStringList(_topicsKey, sqliteTopics);
    }

    final serverRefreshSucceeded =
        await _refreshTopicsFromServer(djangoUserId, preferences);

    final refreshedTopics =
        await _topicRepository.getSelectedTopics(djangoUserId);

    if (refreshedTopics.isNotEmpty) {
      await preferences.setStringList(_topicsKey, refreshedTopics);
    } else if (serverRefreshSucceeded) {
      await preferences.remove(_topicsKey);
    }
  }

  Future<bool> _refreshTopicsFromServer(
    int djangoUserId,
    SharedPreferences preferences,
  ) async {
    try {
      final response = await _apiClient
          .get('/api/articles/my-topics/')
          .timeout(_refreshTimeout);

      if (response.statusCode != 200) return false;

      final data = _apiClient.decodeResponse(response)['data'];
      if (data is! List) return false;

      final topics = data
          .whereType<Map>()
          .map((topic) => Map<String, dynamic>.from(topic))
          .where((topic) => topic['name'] is String)
          .map((topic) => topic['name'] as String)
          .toList();

      final topicRecords = await _topicRepository.getTopics();
      final topicIdsByName = {
        for (final topic in topicRecords) topic.name: topic.id,
      };

      await _topicRepository.replaceSelectedTopics(
        djangoUserId,
        topics
            .map((name) => topicIdsByName[name])
            .whereType<int>()
            .toList(),
      );

      await preferences.setStringList(_topicsKey, topics);
      return true;
    } on TimeoutException {
      return false;
    } on http.ClientException {
      return false;
    } on SocketException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> clearUserPreferences() async {
    final user = await AuthService.instance.currentUser();

    if (user != null && user.id != 0) {
      await _topicRepository.replaceSelectedTopics(user.id, const []);

      try {
        final response = await _apiClient
            .put('/api/articles/my-topics/', body: {'topic_ids': <int>[]})
            .timeout(_timeout);

        if (response.statusCode != 200) {
          throw Exception(_apiClient.errorMessage(response));
        }
      } catch (_) {
        await _syncQueueRepository.enqueue(
          entityType: 'user_topics',
          operation: 'PUT',
          payload: jsonEncode({'topic_ids': <int>[]}),
        );
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_topicsKey);
  }
}
