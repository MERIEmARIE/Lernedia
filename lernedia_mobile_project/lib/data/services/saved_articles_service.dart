import 'dart:async';
import 'dart:convert';

import '../../core/network/api_client.dart';
import '../../models/artilce.dart';
import '../../screens/authentication/services/auth_service.dart';
import '../repositories/saved_article_repository.dart';
import '../repositories/sqlite_saved_article_repository.dart';
import '../repositories/sqlite_sync_queue_repository.dart';
import '../repositories/sync_queue_repository.dart';

class SavedArticlesService {
  static const Duration _timeout = Duration(seconds: 15);

  final ApiClient _apiClient;
  final SavedArticleRepository _repository;
  final SyncQueueRepository _syncQueueRepository;

  SavedArticlesService({
    ApiClient? apiClient,
    SavedArticleRepository? repository,
    SyncQueueRepository? syncQueueRepository,
  })  : _apiClient = apiClient ?? ApiClient(),
        _repository = repository ?? SqliteSavedArticleRepository(),
        _syncQueueRepository =
            syncQueueRepository ?? SqliteSyncQueueRepository();

  Future<int?> _getDjangoUserId() async {
    final cachedId = await _syncQueueRepository.getState('django_user_id');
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

  Future<void> saveArticle(Article article, {String? category}) async {
    if (article.articleUrl.trim().isEmpty) {
      throw Exception('This article does not have a valid URL.');
    }

    final djangoUserId = await _getDjangoUserId();
    if (djangoUserId == null) {
      throw Exception('You must be logged in to save articles.');
    }

    final localId = await _repository.insertOrUpdate(
      djangoUserId,
      article,
      category: category,
    );

    final payload = {
      'title': article.title,
      'summary': article.summary,
      'image_url': article.imageUrl ?? '',
      'article_url': article.articleUrl,
      'category': category ?? article.category,
    };

    try {
      final response = await _apiClient
          .post('/api/articles/saved/', body: payload)
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = _apiClient.decodeResponse(response);
        final serverId = data['id'];

        if (serverId is int) {
          await _repository.setServerId(localId, serverId);
        }
        await _repository.markSynced(localId);
        return;
      }

      await _syncQueueRepository.enqueue(
        entityType: 'saved_article',
        entityId: localId,
        operation: 'POST',
        payload: jsonEncode(payload),
      );
    } catch (_) {
      await _syncQueueRepository.enqueue(
        entityType: 'saved_article',
        entityId: localId,
        operation: 'POST',
        payload: jsonEncode(payload),
      );
    }
  }

  Future<List<Article>> getSavedArticles() async {
    final djangoUserId = await _getDjangoUserId();

    if (djangoUserId == null) return <Article>[];

    final cachedArticles =
        await _repository.getSavedArticles(djangoUserId);

    unawaited(_refreshFromServer(djangoUserId));

    return cachedArticles;
  }

  Future<void> _refreshFromServer(int djangoUserId) async {
    try {
      final response = await _apiClient
          .get('/api/articles/saved/')
          .timeout(_timeout);

      if (response.statusCode != 200) return;

      final data = _apiClient.decodeResponse(response)['data'];
      if (data is! List) return;

      for (final item in data.whereType<Map>()) {
        final map = Map<String, dynamic>.from(item);
        final article = Article.fromSavedJson(map);

        await _repository.insertOrUpdate(
          djangoUserId,
          article,
          category: article.category,
          dirty: false,
        );
      }
    } catch (_) {
      // Local SQLite remains the fallback cache.
    }
  }

  Future<void> removeArticle(String articleTitle) async {
    final djangoUserId = await _getDjangoUserId();
    if (djangoUserId == null) return;

    final articles = await _repository.getSavedArticles(djangoUserId);
    final matches = articles.where(
      (article) => article.title == articleTitle,
    );

    if (matches.isEmpty) return;

    final article = matches.first;

    await _repository.markDeleted(
      djangoUserId,
      article.articleUrl,
    );

    final payload = <String, dynamic>{
      'article_url': article.articleUrl,
      'server_id': article.savedId,
    };

    if (article.savedId == null) {
      await _syncQueueRepository.enqueue(
        entityType: 'saved_article',
        operation: 'DELETE',
        payload: jsonEncode(payload),
      );
      return;
    }

    try {
      final response = await _apiClient
          .delete('/api/articles/saved/${article.savedId}/')
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      }

      await _syncQueueRepository.enqueue(
        entityType: 'saved_article',
        operation: 'DELETE',
        payload: jsonEncode(payload),
      );
    } catch (_) {
      await _syncQueueRepository.enqueue(
        entityType: 'saved_article',
        operation: 'DELETE',
        payload: jsonEncode(payload),
      );
    }
  }

  Future<bool> isArticleSaved(String articleTitle) async {
    final djangoUserId = await _getDjangoUserId();
    if (djangoUserId == null) return false;

    final articles =
        await _repository.getSavedArticles(djangoUserId);

    return articles.any((article) => article.title == articleTitle);
  }
}
