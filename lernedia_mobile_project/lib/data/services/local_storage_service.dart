import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_client.dart';
import '../../models/user_preferences.dart';

class LocalStorageService {
  static const String _topicsKey = 'selected_topics';
  static const Duration _timeout = Duration(seconds: 15);

  final ApiClient _apiClient;

  LocalStorageService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<void> saveUserPreferences(UserPreferences preferences) async {
    if (preferences.selectedTopics.length > 3) {
      throw Exception('You can select a maximum of 3 topics.');
    }

    final topicsResponse = await _apiClient
        .get('/api/articles/topics/', authenticated: false)
        .timeout(_timeout);

    if (topicsResponse.statusCode != 200) {
      throw Exception(_apiClient.errorMessage(topicsResponse));
    }

    final topicsData = _apiClient.decodeResponse(topicsResponse)['data'];

    if (topicsData is! List) {
      throw Exception('The server returned an invalid topics list.');
    }

    final topicIdsByName = <String, int>{};

    for (final item in topicsData) {
      if (item is Map<String, dynamic> &&
          item['name'] is String &&
          item['id'] is int) {
        topicIdsByName[item['name'] as String] = item['id'] as int;
      }
    }

    final selectedIds = <int>[];

    for (final name in preferences.selectedTopics) {
      final id = topicIdsByName[name];

      if (id == null) {
        throw Exception('Unknown topic: $name');
      }

      selectedIds.add(id);
    }

    final response = await _apiClient
        .put('/api/articles/my-topics/', body: {'topic_ids': selectedIds})
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception(_apiClient.errorMessage(response));
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(_topicsKey, preferences.selectedTopics);
  }

  Future<UserPreferences> getUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final cachedTopics = prefs.getStringList(_topicsKey) ?? [];

    try {
      final response = await _apiClient
          .get('/api/articles/my-topics/')
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw Exception(_apiClient.errorMessage(response));
      }

      final data = _apiClient.decodeResponse(response)['data'];

      if (data is! List) {
        throw Exception('The server returned an invalid selected-topics list.');
      }

      final topics = data
          .whereType<Map<String, dynamic>>()
          .map((topic) => topic['name'] as String?)
          .whereType<String>()
          .toList();

      await prefs.setStringList(_topicsKey, topics);

      return UserPreferences(selectedTopics: topics);
    } catch (_) {
      // Use cached preferences when the server is unavailable.
      return UserPreferences(selectedTopics: cachedTopics);
    }
  }

  Future<void> clearUserPreferences() async {
    final response = await _apiClient
        .put('/api/articles/my-topics/', body: {'topic_ids': <int>[]})
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception(_apiClient.errorMessage(response));
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_topicsKey);
  }
}
