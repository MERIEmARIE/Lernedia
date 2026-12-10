import '../../core/network/api_client.dart';
import '../../models/quiz_question.dart';

class QuizApiService {
  final ApiClient _api = ApiClient();

  Future<GeneratedQuiz> generateQuiz({
    required String articleTitle,
    required String category,
    required String articleContent,
  }) async {
    try {
      final response = await _api.post(
        '/api/quizzes/generate/',
        body: {
          'article_title': articleTitle,
          'category': category,
          'article_content': articleContent,
        },
      ).timeout(const Duration(seconds: 90));

      final data = _api.decodeResponse(response);

      if (response.statusCode != 200) {
        throw Exception(_api.errorMessage(response));
      }

      if (data['questions'] is! List || data['quiz_id'] == null) {
        throw Exception('Invalid quiz response from server.');
      }

      final questions = (data['questions'] as List)
          .map((item) => QuizQuestion.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList();

      if (questions.isEmpty) {
        throw Exception('No questions were generated.');
      }

      return GeneratedQuiz(
        id: data['quiz_id'] as int,
        questions: questions,
      );
    } catch (error) {
      if (error is Exception) rethrow;
      throw Exception('Unable to connect to the quiz server.');
    }
  }

  Future<Map<String, dynamic>> submitQuiz({
    required int quizId,
    required List<int> answers,
  }) async {
    final response = await _api.post(
      '/api/quizzes/submit/',
      body: {
        'quiz_id': quizId,
        'answers': answers,
      },
    ).timeout(const Duration(seconds: 30));

    final data = _api.decodeResponse(response);

    if (response.statusCode != 201) {
      throw Exception(_api.errorMessage(response));
    }

    return data;
  }

  Future<List<Map<String, dynamic>>> getQuizHistory() async {
    final response = await _api.get(
      '/api/quizzes/history/',
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception(_api.errorMessage(response));
    }

    final decoded = _api.decodeResponse(response);

    if (decoded['data'] is List) {
      return List<Map<String, dynamic>>.from(
        (decoded['data'] as List).map(
          (item) => Map<String, dynamic>.from(item as Map),
        ),
      );
    }

    return [];
  }
}

class GeneratedQuiz {
  final int id;
  final List<QuizQuestion> questions;

  const GeneratedQuiz({
    required this.id,
    required this.questions,
  });
}
