import 'package:sqflite/sqflite.dart';

import '../databases/app_database.dart';
import 'quiz_attempt_repository.dart';

class SqliteQuizAttemptRepository implements QuizAttemptRepository {
  Future<Database> get _db => AppDatabase.instance.db;

  @override
  Future<int> insertAttempt({
    required int djangoUserId,
    required int? quizId,
    required int? serverId,
    required String articleTitle,
    required String category,
    required int score,
    required int totalQuestions,
    required List<QuizAnswerRecord> answers,
  }) async {
    final db = await _db;
    final now = DateTime.now().toUtc().toIso8601String();

    return db.transaction((transaction) async {
      final localId = await transaction.insert(
        'quiz_attempts',
        {
          'django_user_id': djangoUserId,
          'server_id': serverId,
          'quiz_id': quizId,
          'article_title': articleTitle,
          'category': category,
          'score': score,
          'total_questions': totalQuestions,
          'attempted_at': now,
          'dirty': 1,
          'updated_at': now,
        },
      );

      for (final answer in answers) {
        await transaction.insert('quiz_answers', {
          'attempt_id': localId,
          'question_index': answer.questionIndex,
          'selected_answer': answer.selectedAnswer,
          'is_correct': answer.isCorrect ? 1 : 0,
        });
      }

      return localId;
    });
  }

  @override
  Future<List<QuizAttemptRecord>> getAttempts(int djangoUserId) async {
    final db = await _db;
    final attemptRows = await db.query(
      'quiz_attempts',
      where: 'django_user_id = ?',
      whereArgs: [djangoUserId],
      orderBy: 'attempted_at DESC',
    );

    final records = <QuizAttemptRecord>[];

    for (final row in attemptRows) {
      final localId = row['id'] as int;
      final answerRows = await db.query(
        'quiz_answers',
        where: 'attempt_id = ?',
        whereArgs: [localId],
        orderBy: 'question_index ASC',
      );

      records.add(
        QuizAttemptRecord(
          localId: localId,
          serverId: row['server_id'] as int?,
          quizId: row['quiz_id'] as int?,
          articleTitle: row['article_title'] as String,
          category: row['category'] as String? ?? 'General',
          score: row['score'] as int,
          totalQuestions: row['total_questions'] as int,
          attemptedAt:
              DateTime.tryParse(row['attempted_at'] as String) ??
              DateTime.fromMillisecondsSinceEpoch(0),
          answers: answerRows
              .map(
                (answer) => QuizAnswerRecord(
                  questionIndex: answer['question_index'] as int,
                  selectedAnswer: answer['selected_answer'] as int,
                  isCorrect: (answer['is_correct'] as int) == 1,
                ),
              )
              .toList(),
        ),
      );
    }

    return records;
  }

  @override
  Future<void> setServerId(int localId, int serverId) async {
    final db = await _db;
    await db.update(
      'quiz_attempts',
      {'server_id': serverId},
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  @override
  Future<void> markSynced(int localId) async {
    final db = await _db;
    await db.update(
      'quiz_attempts',
      {'dirty': 0},
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  @override
  Future<void> cacheServerAttempt(
    int djangoUserId,
    Map<String, dynamic> attempt,
  ) async {
    final db = await _db;
    final serverId = (attempt['attempt_id'] as num?)?.toInt();

    if (serverId == null) return;

    await db.transaction((transaction) async {
      final existing = await transaction.query(
        'quiz_attempts',
        columns: ['id', 'dirty'],
        where: 'django_user_id = ? AND server_id = ?',
        whereArgs: [djangoUserId, serverId],
        limit: 1,
      );

      if (existing.isNotEmpty && existing.first['dirty'] == 1) {
        return;
      }

      final values = <String, Object?>{
        'django_user_id': djangoUserId,
        'server_id': serverId,
        'quiz_id': (attempt['quiz_id'] as num?)?.toInt(),
        'article_title': attempt['article_title'] as String? ?? 'Quiz',
        'category': attempt['category'] as String? ?? 'General',
        'score': (attempt['score'] as num?)?.toInt() ?? 0,
        'total_questions':
            (attempt['total_questions'] as num?)?.toInt() ?? 0,
        'attempted_at': attempt['attempted_at']?.toString() ??
            DateTime.now().toUtc().toIso8601String(),
        'dirty': 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

      late final int localId;

      if (existing.isEmpty) {
        localId = await transaction.insert('quiz_attempts', values);
      } else {
        localId = existing.first['id'] as int;
        await transaction.update(
          'quiz_attempts',
          values,
          where: 'id = ?',
          whereArgs: [localId],
        );
        await transaction.delete(
          'quiz_answers',
          where: 'attempt_id = ?',
          whereArgs: [localId],
        );
      }

      final answers = attempt['answers'];
      if (answers is List) {
        for (final answer in answers.whereType<Map>()) {
          await transaction.insert('quiz_answers', {
            'attempt_id': localId,
            'question_index':
                (answer['question_index'] as num?)?.toInt() ?? 0,
            'selected_answer':
                (answer['selected_answer'] as num?)?.toInt() ?? 0,
            'is_correct':
                (answer['is_correct'] as bool? ?? false) ? 1 : 0,
          });
        }
      }
    });
  }
}
