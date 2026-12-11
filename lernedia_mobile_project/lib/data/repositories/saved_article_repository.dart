import '../../models/artilce.dart';

abstract class SavedArticleRepository {
  Future<List<Article>> getSavedArticles(int djangoUserId);

  Future<int> insertOrUpdate(
    int djangoUserId,
    Article article, {
    String? category,
    bool dirty = true,
  });

  Future<void> markDeleted(int djangoUserId, String articleUrl);
  Future<void> setServerId(int localId, int serverId);
  Future<void> markSynced(int localId);
}
