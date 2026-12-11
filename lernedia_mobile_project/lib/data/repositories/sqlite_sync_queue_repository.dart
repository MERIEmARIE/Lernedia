import 'package:sqflite/sqflite.dart';

import '../databases/app_database.dart';
import 'sync_queue_repository.dart';

class SqliteSyncQueueRepository implements SyncQueueRepository {
  Future<Database> get _db => AppDatabase.instance.db;

  @override
  Future<int> enqueue({
    required String entityType,
    int? entityId,
    required String operation,
    required String payload,
    int? djangoUserId,
  }) async {
    final db = await _db;
    final now = DateTime.now().toUtc().toIso8601String();

    if (djangoUserId == null) {
      final state = await db.query(
        'sync_state',
        columns: ['value'],
        where: 'key = ?',
        whereArgs: ['django_user_id'],
        limit: 1,
      );
      djangoUserId = state.isEmpty
          ? null
          : int.tryParse(state.first['value'] as String);
    }

    return db.insert('sync_queue', {
      'entity_type': entityType,
      'entity_id': entityId,
      'operation': operation,
      'payload': payload,
      'retry_count': 0,
      'next_attempt_at': null,
      'last_error': null,
      'created_at': now,
      'updated_at': now,
      'django_user_id': djangoUserId,
    });
  }

  @override
  Future<List<SyncQueueRecord>> getPending() async {
    final db = await _db;
    final now = DateTime.now().toUtc().toIso8601String();

    final rows = await db.query(
      'sync_queue',
      where: 'next_attempt_at IS NULL OR next_attempt_at <= ?',
      whereArgs: [now],
      orderBy: 'id ASC',
    );

    return rows
        .map(
          (row) => SyncQueueRecord(
            id: row['id'] as int,
            entityType: row['entity_type'] as String,
            entityId: row['entity_id'] as int?,
            operation: row['operation'] as String,
            payload: row['payload'] as String,
            retryCount: row['retry_count'] as int,
            lastError: row['last_error'] as String?,
            djangoUserId: row['django_user_id'] as int?,
          ),
        )
        .toList();
  }

  @override
  Future<void> markAttempted(int id, String? error) async {
    final db = await _db;

    await db.rawUpdate('''
      UPDATE sync_queue
      SET retry_count = retry_count + 1,
          last_error = ?,
          next_attempt_at = ?,
          updated_at = ?
      WHERE id = ?
    ''', [
      error,
      error == null
          ? null
          : DateTime.now().add(const Duration(minutes: 5)).toUtc().toIso8601String(),
      DateTime.now().toUtc().toIso8601String(),
      id,
    ]);
  }

  @override
  Future<void> remove(int id) async {
    final db = await _db;
    await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> setState(String key, String value) async {
    final db = await _db;
    await db.insert(
      'sync_state',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<String?> getState(String key) async {
    final db = await _db;
    final rows = await db.query(
      'sync_state',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );

    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  @override
  Future<void> clearAccountState() async {
    final db = await _db;
    await db.delete('sync_state');
  }

  @override
  Future<void> clearAccountData(int djangoUserId) async {
    final db = await _db;

    await db.transaction((transaction) async {
      await transaction.delete(
        'user_topics',
        where: 'django_user_id = ?',
        whereArgs: [djangoUserId],
      );
      await transaction.delete(
        'saved_articles',
        where: 'django_user_id = ?',
        whereArgs: [djangoUserId],
      );
      await transaction.delete(
        'reading_history',
        where: 'django_user_id = ?',
        whereArgs: [djangoUserId],
      );
      await transaction.delete(
        'quiz_attempts',
        where: 'django_user_id = ?',
        whereArgs: [djangoUserId],
      );
      await transaction.delete(
        'profiles',
        where: 'django_user_id = ?',
        whereArgs: [djangoUserId],
      );
      await transaction.delete('sync_queue');
      await transaction.delete('sync_state');
    });
  }

  @override
  Future<void> prepareAccount(int djangoUserId) async {
    await setState('django_user_id', djangoUserId.toString());
  }
}
