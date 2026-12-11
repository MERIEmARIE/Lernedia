import 'package:sqflite/sqflite.dart';

import '../databases/app_database.dart';
import 'topic_repository.dart';

class SqliteTopicRepository implements TopicRepository {
  Future<Database> get _db => AppDatabase.instance.db;

  @override
  Future<List<TopicRecord>> getTopics() async {
    final db = await _db;
    final rows = await db.query('topics', orderBy: 'name ASC');

    return rows
        .map(
          (row) => TopicRecord(
            id: row['id'] as int,
            serverId: row['server_id'] as int?,
            name: row['name'] as String,
            description: row['description'] as String? ?? '',
          ),
        )
        .toList();
  }

  @override
  Future<void> replaceTopics(List<Map<String, dynamic>> topics) async {
    final db = await _db;

    await db.transaction((transaction) async {
      await transaction.delete('topics');

      for (final topic in topics) {
        final serverId = topic['id'];
        final name = topic['name'];

        if (serverId is int && name is String) {
          await transaction.insert(
            'topics',
            {
              'id': serverId,
              'server_id': serverId,
              'name': name,
              'description': topic['description'] as String? ?? '',
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  @override
  Future<List<String>> getSelectedTopics(int djangoUserId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT t.name
      FROM user_topics ut
      JOIN topics t ON t.id = ut.topic_id
      WHERE ut.django_user_id = ?
      ORDER BY t.name ASC
    ''', [djangoUserId]);

    return rows.map((row) => row['name'] as String).toList();
  }

  @override
  Future<void> replaceSelectedTopics(
    int djangoUserId,
    List<int> topicIds,
  ) async {
    final db = await _db;

    await db.transaction((transaction) async {
      await transaction.delete(
        'user_topics',
        where: 'django_user_id = ?',
        whereArgs: [djangoUserId],
      );

      for (final topicId in topicIds) {
        await transaction.insert(
          'user_topics',
          {
            'django_user_id': djangoUserId,
            'topic_id': topicId,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }
}
