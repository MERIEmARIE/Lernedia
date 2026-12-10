import '../../core/network/api_client.dart';
import '../../models/artilce.dart';

class SavedArticlesService {
  final ApiClient _apiClient;

  SavedArticlesService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<void> saveArticle(Article article, {String? category}) async {
    if (article.articleUrl.trim().isEmpty) {
      throw Exception('This article does not have a valid URL.');
    }

    final response = await _apiClient.post(
      '/api/articles/saved/',
      body: {
        'title': article.title,
        'summary': article.summary,
        'image_url': article.imageUrl ?? '',
        'article_url': article.articleUrl,
        'category': category ?? article.category,
      },
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_apiClient.errorMessage(response));
    }
  }

  Future<List<Article>> getSavedArticles() async {
    final response = await _apiClient.get('/api/articles/saved/');

    if (response.statusCode != 200) {
      throw Exception(_apiClient.errorMessage(response));
    }

    final decoded = _apiClient.decodeResponse(response);
    final data = decoded['data'];

    if (data is! List) {
      throw Exception('The server returned an invalid saved-articles list.');
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(Article.fromSavedJson)
        .toList();
  }

  Future<void> removeArticle(String articleTitle) async {
    final articles = await getSavedArticles();

    final matches = articles.where((article) => article.title == articleTitle);

    if (matches.isEmpty) return;

    final article = matches.first;

    if (article.savedId == null) {
      throw Exception('The saved article has no server ID.');
    }

    final response = await _apiClient.delete(
      '/api/articles/saved/${article.savedId}/',
    );

    if (response.statusCode != 200) {
      throw Exception(_apiClient.errorMessage(response));
    }
  }

  Future<bool> isArticleSaved(String articleTitle) async {
    final articles = await getSavedArticles();

    return articles.any((article) => article.title == articleTitle);
  }
}
