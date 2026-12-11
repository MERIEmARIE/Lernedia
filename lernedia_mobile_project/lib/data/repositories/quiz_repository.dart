import 'dart:async';
import 'dart:convert';

import '../services/quiz_api_service.dart';
import '../../screens/authentication/services/auth_service.dart';
import 'quiz_attempt_repository.dart';
import 'sqlite_quiz_attempt_repository.dart';
import 'sqlite_sync_queue_repository.dart';
import 'sync_queue_repository.dart';

class QuizRepository {
  final QuizApiService apiService;
  final QuizAttemptRepository attemptRepository;
  final SyncQueueRepository syncQueueRepository;

  QuizRepository({
    QuizApiService? apiService,
    QuizAttemptRepository? attemptRepository,
    SyncQueueRepository? syncQueueRepository,
  })  : apiService = apiService ?? QuizApiService(),
        attemptRepository =
            attemptRepository ?? SqliteQuizAttemptRepository(),
        syncQueueRepository =
            syncQueueRepository ?? SqliteSyncQueueRepository();

  Future<GeneratedQuiz> generateQuestions({
    required String articleTitle,
    required String category,
    required String articleContent,
  }) {
    return apiService.generateQuiz(
      articleTitle: articleTitle,
      category: category,
      articleContent: articleContent,
    );
  }

  Future<int?> _getDjangoUserId() async {
    final cachedId =
        await syncQueueRepository.getState('django_user_id');
    final parsedCachedId = int.tryParse(cachedId ?? '');

    if (parsedCachedId != null && parsedCachedId != 0) {
      return parsedCachedId;
    }

    final user = await AuthService.instance.currentUser();
    if (user == null || user.id == 0) return null;

    await syncQueueRepository.setState(
      'django_user_id',
      user.id.toString(),
    );
    return user.id;
  }

  Future<Map<String, dynamic>> submitQuiz({
    required int quizId,
    required List<int> answers,
    required String articleTitle,
    required String category,
    required int score,
    required List<bool> answerCorrectness,
  }) async {
    final djangoUserId = await _getDjangoUserId();

    try {
      final result = await apiService.submitQuiz(
        quizId: quizId,
        answers: answers,
      );

      if (djangoUserId != null) {
        final totalQuestions =
            (result['total_questions'] as num?)?.toInt() ??
            answers.length;

        final answerRecords = <QuizAnswerRecord>[];
        final serverAnswers = result['answers'];

        if (serverAnswers is List) {
          for (final item in serverAnswers.whereType<Map>()) {
            answerRecords.add(
              QuizAnswerRecord(
                questionIndex:
                    (item['question_index'] as num?)?.toInt() ?? 0,
                selectedAnswer:
                    (item['selected_answer'] as num?)?.toInt() ?? 0,
                isCorrect: item['is_correct'] as bool? ?? false,
              ),
            );
          }
        } else {
          for (var index = 0; index < answers.length; index++) {
            answerRecords.add(
              QuizAnswerRecord(
                questionIndex: index,
                selectedAnswer: answers[index],
                isCorrect: false,
              ),
            );
          }
        }

        final localId = await attemptRepository.insertAttempt(
          djangoUserId: djangoUserId,
          quizId: quizId,
          serverId: (result['attempt_id'] as num?)?.toInt(),
          articleTitle: articleTitle,
          category: category,
          score: score,
          totalQuestions: totalQuestions,
          answers: answerRecords,
        );

        final serverId = (result['attempt_id'] as num?)?.toInt();
        if (serverId != null) {
          await attemptRepository.setServerId(localId, serverId);
        }
        await attemptRepository.markSynced(localId);
      }

      return result;
    } catch (_) {
      if (djangoUserId == null) rethrow;

      final localId = await attemptRepository.insertAttempt(
        djangoUserId: djangoUserId,
        quizId: quizId,
        serverId: null,
        articleTitle: articleTitle,
        category: category,
        score: score,
        totalQuestions: answers.length,
        answers: answers
            .asMap()
            .entries
            .map(
              (entry) => QuizAnswerRecord(
                questionIndex: entry.key,
                selectedAnswer: entry.value,
                isCorrect: entry.key < answerCorrectness.length
                    ? answerCorrectness[entry.key]
                    : false,
              ),
            )
            .toList(),
      );

      await syncQueueRepository.enqueue(
        entityType: 'quiz_attempt',
        entityId: localId,
        operation: 'POST',
        payload: jsonEncode({
          'quiz_id': quizId,
          'answers': answers,
        }),
      );

      return {
        'attempt_id': localId,
        'quiz_id': quizId,
        'article_title': articleTitle,
        'score': score,
        'total_questions': answers.length,
        'percentage': answers.isEmpty
            ? 0
            : ((score / answers.length) * 100).round(),
        'answers': answers
            .asMap()
            .entries
            .map(
              (entry) => {
                'question_index': entry.key,
                'selected_answer': entry.value,
                'is_correct': entry.key < answerCorrectness.length
                    ? answerCorrectness[entry.key]
                    : false,
              },
            )
            .toList(),
        'attempted_at': DateTime.now().toUtc().toIso8601String(),
      };
    }
  }

  Future<List<Map<String, dynamic>>> getQuizHistory() async {
    final djangoUserId = await _getDjangoUserId();

    if (djangoUserId == null) {
      return <Map<String, dynamic>>[];
    }

    final cachedAttempts =
        await attemptRepository.getAttempts(djangoUserId);

    unawaited(_refreshQuizHistory(djangoUserId));

    return cachedAttempts
        .map(
          (attempt) => <String, dynamic>{
            'attempt_id': attempt.serverId ?? attempt.localId,
            'quiz_id': attempt.quizId,
            'article_title': attempt.articleTitle,
            'category': attempt.category,
            'score': attempt.score,
            'total_questions': attempt.totalQuestions,
            'percentage': attempt.totalQuestions == 0
                ? 0
                : ((attempt.score / attempt.totalQuestions) * 100).round(),
            'attempted_at': attempt.attemptedAt.toIso8601String(),
            'answers': attempt.answers
                .map(
                  (answer) => <String, dynamic>{
                    'question_index': answer.questionIndex,
                    'selected_answer': answer.selectedAnswer,
                    'is_correct': answer.isCorrect,
                  },
                )
                .toList(),
          },
        )
        .toList();
  }

  Future<void> _refreshQuizHistory(int djangoUserId) async {
    try {
      final serverHistory = await apiService.getQuizHistory();

      for (final attempt in serverHistory) {
        await attemptRepository.cacheServerAttempt(
          djangoUserId,
          attempt,
        );
      }
    } catch (_) {
      // Local quiz history remains the fallback cache.
    }
  }
}
