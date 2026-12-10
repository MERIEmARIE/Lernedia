import '../services/quiz_api_service.dart';

class QuizRepository {
  final QuizApiService apiService;

  QuizRepository({QuizApiService? apiService})
      : apiService = apiService ?? QuizApiService();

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

  Future<Map<String, dynamic>> submitQuiz({
    required int quizId,
    required List<int> answers,
  }) {
    return apiService.submitQuiz(
      quizId: quizId,
      answers: answers,
    );
  }

  Future<List<Map<String, dynamic>>> getQuizHistory() {
    return apiService.getQuizHistory();
  }
}
