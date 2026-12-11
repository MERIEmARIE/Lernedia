import 'package:sqflite/sqflite.dart';

import '../../models/artilce.dart';
import '../databases/app_database.dart';
import 'saved_article_repository.dart';

class SqliteSavedArticleRepository implements SavedArticleRepository {
  Future<Database> get _db => AppDatabase.instance.db;

  @override
  Future<List<Article>> getSavedArticles(int djangoUserId) async {
    final db = await _db;
    final rows = await db.query(
      'saved_articles',
      where: 'django_user_id = ? AND is_deleted = 0',
      whereArgs: [djangoUserId],
      orderBy: 'updated_at DESC, id DESC',
    );

    return rows
        .map(
          (row) => Article(
            savedId: row['server_id'] as int?,
            title: row['title'] as String,
            summary: row['summary'] as String? ?? '',
            imageUrl: row['image_url'] as String?,
            articleUrl: row['article_url'] as String,
            category: row['category'] as String? ?? 'General',
          ),
        )
        .toList();
  }

  @override
  Future<int> insertOrUpdate(
    int djangoUserId,
    Article article, {
    String? category,
    bool dirty = true,
  }) async {
    final db = await _db;
    final now = DateTime.now().toUtc().toIso8601String();

    final existing = await db.query(
      'saved_articles',
      columns: ['id', 'dirty', 'is_deleted'],
      where: 'django_user_id = ? AND article_url = ?',
      whereArgs: [djangoUserId, article.articleUrl],
      limit: 1,
    );

    final values = <String, Object?>{
      'django_user_id': djangoUserId,
      'server_id': article.savedId,
      'title': article.title,
      'summary': article.summary,
      'image_url': article.imageUrl,
      'article_url': article.articleUrl,
      'category': category ?? article.category,
      'is_deleted': 0,
      'dirty': dirty ? 1 : 0,
      'updated_at': now,
    };

    if (existing.isEmpty) {
      return db.insert('saved_articles', values);
    }

    if (existing.isNotEmpty &&
        (!dirty || existing.first['is_deleted'] == 1) &&
        existing.first['dirty'] == 1) {
      return existing.first['id'] as int;
    }

    final id = existing.first['id'] as int;
    await db.update(
      'saved_articles',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    return id;
  }

  @override
  Future<void> markDeleted(int djangoUserId, String articleUrl) async {
    final db = await _db;
    await db.update(
      'saved_articles',
      {
        'is_deleted': 1,
        'dirty': 1,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'django_user_id = ? AND article_url = ?',
      whereArgs: [djangoUserId, articleUrl],
    );
  }

  @override
  Future<void> setServerId(int localId, int serverId) async {
    final db = await _db;
    await db.update(
      'saved_articles',
      {'server_id': serverId},
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  @override
  Future<void> markSynced(int localId) async {
    final db = await _db;
    await db.update(
      'saved_articles',
      {'dirty': 0},
      where: 'id = ?',
      whereArgs: [localId],
    );
  }
}
