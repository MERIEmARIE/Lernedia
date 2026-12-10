import '../../core/network/api_client.dart';
import '../../models/reading_history_entry.dart';

class ReadingHistoryService {
  final ApiClient _apiClient;

  ReadingHistoryService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<int> startReading({
    required String title,
    required String articleUrl,
    required String category,
  }) async {
    if (articleUrl.trim().isEmpty) {
      throw Exception('This article does not have a valid URL.');
    }

    final response = await _apiClient.post(
      '/api/articles/history/',
      body: {
        'title': title,
        'article_url': articleUrl,
        'category': category,
        'progress': 0,
        'duration_seconds': 0,
      },
    );

    if (response.statusCode != 201) {
      throw Exception(_apiClient.errorMessage(response));
    }

    final data = _apiClient.decodeResponse(response);
    final id = data['id'];

    if (id is! int) {
      throw Exception('The server did not return a history entry ID.');
    }

    return id;
  }

  Future<void> updateReading({
    required int historyId,
    required int progress,
    required int durationSeconds,
  }) async {
    final response = await _apiClient.patch(
      '/api/articles/history/$historyId/',
      body: {
        'progress': progress.clamp(0, 100),
        'duration_seconds': durationSeconds < 0 ? 0 : durationSeconds,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(_apiClient.errorMessage(response));
    }
  }

  Future<List<ReadingHistoryEntry>> getHistory() async {
    final response = await _apiClient.get('/api/articles/history/');

    if (response.statusCode != 200) {
      throw Exception(_apiClient.errorMessage(response));
    }

    final decoded = _apiClient.decodeResponse(response);
    final data = decoded['data'];

    if (data is! List) {
      throw Exception('The server returned an invalid reading history.');
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(ReadingHistoryEntry.fromJson)
        .toList();
  }

  Future<void> deleteEntry(int historyId) async {
    final response = await _apiClient.delete(
      '/api/articles/history/$historyId/',
    );

    if (response.statusCode != 200) {
      throw Exception(_apiClient.errorMessage(response));
    }
  }
}
