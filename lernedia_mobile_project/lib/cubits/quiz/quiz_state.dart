import '../../models/quiz_question.dart';

enum QuizStatus {
  initial,
  loading,
  success,
  submitting,
  completed,
  failure,
}

class QuizState {
  final QuizStatus status;
  final int? quizId;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int? selectedIndex;
  final bool hasChecked;
  final List<bool> results;
  final String? errorMessage;
  final Map<String, dynamic>? submissionResult;

  const QuizState({
    this.status = QuizStatus.initial,
    this.quizId,
    this.questions = const [],
    this.currentIndex = 0,
    this.selectedIndex,
    this.hasChecked = false,
    this.results = const [],
    this.errorMessage,
    this.submissionResult,
  });
}
