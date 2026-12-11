class QuizAnswerRecord {
  final int questionIndex;
  final int selectedAnswer;
  final bool isCorrect;

  const QuizAnswerRecord({
    required this.questionIndex,
    required this.selectedAnswer,
    required this.isCorrect,
  });
}

class QuizAttemptRecord {
  final int localId;
  final int? serverId;
  final int? quizId;
  final String articleTitle;
  final String category;
  final int score;
  final int totalQuestions;
  final DateTime attemptedAt;
  final List<QuizAnswerRecord> answers;

  const QuizAttemptRecord({
    required this.localId,
    this.serverId,
    this.quizId,
    required this.articleTitle,
    this.category = 'General',
    required this.score,
    required this.totalQuestions,
    required this.attemptedAt,
    this.answers = const [],
  });
}

abstract class QuizAttemptRepository {
  Future<int> insertAttempt({
    required int djangoUserId,
    required int? quizId,
    required int? serverId,
    required String articleTitle,
    required String category,
    required int score,
    required int totalQuestions,
    required List<QuizAnswerRecord> answers,
  });

  Future<List<QuizAttemptRecord>> getAttempts(int djangoUserId);

  Future<void> setServerId(int localId, int serverId);
  Future<void> markSynced(int localId);

  Future<void> cacheServerAttempt(
    int djangoUserId,
    Map<String, dynamic> attempt,
  );
}
