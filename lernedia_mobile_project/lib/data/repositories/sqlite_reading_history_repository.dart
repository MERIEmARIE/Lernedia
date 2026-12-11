import 'package:sqflite/sqflite.dart';

import '../../models/reading_history_entry.dart';
import '../databases/app_database.dart';
import 'reading_history_repository.dart';

class SqliteReadingHistoryRepository implements ReadingHistoryRepository {
  Future<Database> get _db => AppDatabase.instance.db;

  @override
  Future<int> startReading({
    required int djangoUserId,
    required String title,
    required String articleUrl,
    required String category,
  }) async {
    final db = await _db;
    final now = DateTime.now().toUtc().toIso8601String();

    return db.insert('reading_history', {
      'django_user_id': djangoUserId,
      'title': title,
      'article_url': articleUrl,
      'category': category,
      'progress': 0,
      'duration_seconds': 0,
      'read_at': now,
      'dirty': 1,
      'updated_at': now,
    });
  }

  @override
  Future<void> updateReading({
    required int localId,
    required int progress,
    required int durationSeconds,
  }) async {
    final db = await _db;
    await db.update(
      'reading_history',
      {
        'progress': progress.clamp(0, 100),
        'duration_seconds': durationSeconds < 0 ? 0 : durationSeconds,
        'dirty': 1,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ? OR server_id = ?',
      whereArgs: [localId, localId],
    );
  }

  @override
  Future<List<ReadingHistoryEntry>> getHistory(int djangoUserId) async {
    final db = await _db;
    final rows = await db.query(
      'reading_history',
      where: 'django_user_id = ?',
      whereArgs: [djangoUserId],
      orderBy: 'read_at DESC',
    );

    return rows
        .map(
          (row) => ReadingHistoryEntry(
            id: (row['server_id'] as int?) ?? (row['id'] as int),
            title: row['title'] as String,
            articleUrl: row['article_url'] as String,
            category: row['category'] as String? ?? 'General',
            progress: row['progress'] as int,
            durationSeconds: row['duration_seconds'] as int,
            readAt: DateTime.tryParse(row['read_at'] as String),
          ),
        )
        .toList();
  }

  @override
  Future<void> setServerId(int localId, int serverId) async {
    final db = await _db;
    await db.update(
      'reading_history',
      {'server_id': serverId},
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  @override
  Future<void> markSynced(int localId) async {
    final db = await _db;
    await db.update(
      'reading_history',
      {'dirty': 0},
      where: 'id = ? OR server_id = ?',
      whereArgs: [localId, localId],
    );
  }

  @override
  Future<void> deleteEntry(int djangoUserId, int localOrServerId) async {
    final db = await _db;
    await db.delete(
      'reading_history',
      where: 'django_user_id = ? AND (id = ? OR server_id = ?) ',
      whereArgs: [djangoUserId, localOrServerId, localOrServerId],
    );
  }

  @override
  Future<void> cacheServerHistory(
    int djangoUserId,
    ReadingHistoryEntry entry,
  ) async {
    final db = await _db;
    final existing = await db.query(
      'reading_history',
      columns: ['id', 'dirty'],
      where: 'django_user_id = ? AND article_url = ?',
      whereArgs: [djangoUserId, entry.articleUrl],
      limit: 1,
    );

    if (existing.isNotEmpty && existing.first['dirty'] == 1) {
      return;
    }

    final values = <String, Object?>{
      'django_user_id': djangoUserId,
      'server_id': entry.id,
      'title': entry.title,
      'article_url': entry.articleUrl,
      'category': entry.category,
      'progress': entry.progress,
      'duration_seconds': entry.durationSeconds,
      'read_at': (entry.readAt ?? DateTime.now()).toUtc().toIso8601String(),
      'dirty': 0,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    if (existing.isEmpty) {
      await db.insert('reading_history', values);
      return;
    }

    await db.update(
      'reading_history',
      values,
      where: 'id = ?',
      whereArgs: [existing.first['id'] as int],
    );
  }
}
