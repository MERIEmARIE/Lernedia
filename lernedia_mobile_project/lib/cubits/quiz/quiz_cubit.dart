import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/quiz_repository.dart';
import 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  final QuizRepository repository;
  final String topic;
  final String articleTitle;
  final String articleContent;

  QuizCubit({
    required this.repository,
    required this.topic,
    required this.articleTitle,
    required this.articleContent,
  }) : super(const QuizState());

  final List<int> _answers = [];

  Future<void> loadQuestions() async {
    emit(const QuizState(status: QuizStatus.loading));
    _answers.clear();

    try {
      final quiz = await repository.generateQuestions(
        articleTitle: articleTitle,
        category: topic,
        articleContent: articleContent,
      );

      if (isClosed) return;

      if (quiz.questions.isEmpty) {
        emit(const QuizState(
          status: QuizStatus.failure,
          errorMessage: 'No questions could be generated for this article.',
        ));
        return;
      }

      emit(QuizState(
        status: QuizStatus.success,
        quizId: quiz.id,
        questions: quiz.questions,
      ));
    } catch (error) {
      if (isClosed) return;
      emit(QuizState(
        status: QuizStatus.failure,
        errorMessage: _cleanError(error),
      ));
    }
  }

  void selectAnswer(int index) {
    if (state.hasChecked || state.questions.isEmpty) return;

    final question = state.questions[state.currentIndex];
    if (index < 0 || index >= question.options.length) return;

    emit(QuizState(
      status: state.status,
      quizId: state.quizId,
      questions: state.questions,
      currentIndex: state.currentIndex,
      selectedIndex: index,
      results: state.results,
    ));
  }

  void checkAnswer() {
    if (state.selectedIndex == null || state.hasChecked) return;

    final question = state.questions[state.currentIndex];
    final selected = state.selectedIndex!;

    while (_answers.length <= state.currentIndex) {
      _answers.add(-1);
    }
    _answers[state.currentIndex] = selected;

    emit(QuizState(
      status: QuizStatus.success,
      quizId: state.quizId,
      questions: state.questions,
      currentIndex: state.currentIndex,
      selectedIndex: selected,
      hasChecked: true,
      results: [...state.results, selected == question.correctIndex],
    ));
  }

  Future<void> nextQuestion() async {
    if (!state.hasChecked) return;

    if (state.currentIndex == state.questions.length - 1) {
      await _submitAnswers();
      return;
    }

    emit(QuizState(
      status: QuizStatus.success,
      quizId: state.quizId,
      questions: state.questions,
      currentIndex: state.currentIndex + 1,
      results: state.results,
    ));
  }

  Future<void> retrySubmission() async {
    if (state.questions.isEmpty || !state.hasChecked) return;
    await _submitAnswers();
  }

  Future<void> _submitAnswers() async {
    final quizId = state.quizId;

    if (quizId == null || _answers.length != state.questions.length ||
        _answers.any((answer) => answer < 0)) {
      emit(QuizState(
        status: QuizStatus.failure,
        quizId: state.quizId,
        questions: state.questions,
        currentIndex: state.currentIndex,
        selectedIndex: state.selectedIndex,
        hasChecked: true,
        results: state.results,
        errorMessage: 'Quiz data is incomplete. Please try again.',
      ));
      return;
    }

    emit(QuizState(
      status: QuizStatus.submitting,
      quizId: quizId,
      questions: state.questions,
      currentIndex: state.currentIndex,
      selectedIndex: state.selectedIndex,
      hasChecked: true,
      results: state.results,
    ));

    try {
      final result = await repository.submitQuiz(
        quizId: quizId,
        answers: List<int>.from(_answers),
        articleTitle: articleTitle,
        category: topic,
        score: state.results.where((isCorrect) => isCorrect).length,
        answerCorrectness: List<bool>.from(state.results),
      );

      if (isClosed) return;

      emit(QuizState(
        status: QuizStatus.completed,
        quizId: quizId,
        questions: state.questions,
        currentIndex: state.currentIndex,
        selectedIndex: state.selectedIndex,
        hasChecked: true,
        results: state.results,
        submissionResult: result,
      ));
    } catch (error) {
      if (isClosed) return;

      emit(QuizState(
        status: QuizStatus.failure,
        quizId: quizId,
        questions: state.questions,
        currentIndex: state.currentIndex,
        selectedIndex: state.selectedIndex,
        hasChecked: true,
        results: state.results,
        errorMessage: _cleanError(error),
      ));
    }
  }

  String _cleanError(Object error) =>
      error.toString().replaceFirst('Exception: ', '');
}
