import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../cubits/quiz/quiz_cubit.dart';
import '../../cubits/quiz/quiz_state.dart';
import '../../data/repositories/quiz_repository.dart';
import '../../widgets/quiz_choice_card.dart';
import 'quiz_result_screen.dart';

class QuizScreen extends StatelessWidget {
  final String topic;
  final String articleTitle;
  final String articleContent;
  final String? lessonSubtitle;
  final String? screenTitle;

  const QuizScreen({
    super.key,
    required this.topic,
    required this.articleTitle,
    required this.articleContent,
    this.lessonSubtitle,
    this.screenTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QuizCubit(
        repository: QuizRepository(),
        topic: topic,
        articleTitle: articleTitle,
        articleContent: articleContent,
      )..loadQuestions(),
      child: _QuizView(
        topic: topic,
        lessonSubtitle: lessonSubtitle,
        screenTitle: screenTitle,
      ),
    );
  }
}

class _QuizView extends StatelessWidget {
  final String topic;
  final String? lessonSubtitle;
  final String? screenTitle;

  const _QuizView({
    required this.topic,
    this.lessonSubtitle,
    this.screenTitle,
  });

  QuizChoiceState _optionState(
    QuizState state,
    int index,
    int correctIndex,
  ) {
    if (!state.hasChecked) {
      return state.selectedIndex == index
          ? QuizChoiceState.selected
          : QuizChoiceState.unselected;
    }

    if (index == correctIndex) return QuizChoiceState.correct;
    if (index == state.selectedIndex) return QuizChoiceState.incorrect;

    return QuizChoiceState.unselected;
  }

  @override
  Widget build(BuildContext context) {
    const letters = ['A', 'B', 'C', 'D'];

    return BlocConsumer<QuizCubit, QuizState>(
      listener: (context, state) {
        if (state.status == QuizStatus.completed) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => QuizResultScreen(
                questions: state.questions,
                results: state.results,
                screenTitle: screenTitle ?? '$topic Quiz',
                lessonSubtitle: lessonSubtitle ?? topic,
                submissionResult: state.submissionResult,
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<QuizCubit>();

        if (state.status == QuizStatus.loading ||
            state.status == QuizStatus.initial ||
            state.status == QuizStatus.submitting) {
          return Scaffold(
            appBar: AppBar(
              title: Text(screenTitle ?? '$topic Quiz'),
            ),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  if (state.status == QuizStatus.submitting) ...[
                    const SizedBox(height: 16),
                    const Text('Saving your quiz results...'),
                  ],
                ],
              ),
            ),
          );
        }

        if (state.status == QuizStatus.failure &&
            state.questions.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(screenTitle ?? '$topic Quiz')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.errorMessage ?? 'No questions available.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: cubit.loadQuestions,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (state.status == QuizStatus.failure) {
          return Scaffold(
            appBar: AppBar(title: Text(screenTitle ?? '$topic Quiz')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 40),
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage ?? 'Could not save your results.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: cubit.retrySubmission,
                      child: const Text('Retry saving results'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (state.questions.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('No questions available.')),
          );
        }

        final question = state.questions[state.currentIndex];
        final isCorrect = state.selectedIndex == question.correctIndex;
        final isLastQuestion =
            state.currentIndex == state.questions.length - 1;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              screenTitle ?? '$topic Quiz',
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'QUESTION ${state.currentIndex + 1} OF ${state.questions.length}',
                    style: AppTextStyles.label.copyWith(
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: List.generate(state.questions.length, (i) {
                      return Expanded(
                        child: Container(
                          height: 3.5,
                          margin: EdgeInsets.only(
                            right: i == state.questions.length - 1 ? 0 : 6,
                          ),
                          decoration: BoxDecoration(
                            color: i <= state.currentIndex
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    lessonSubtitle ?? topic,
                    style: AppTextStyles.supporting,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            question.prompt,
                            style: AppTextStyles.montserratHeading,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ...List.generate(question.options.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: QuizChoiceCard(
                                letter: index < letters.length
                                    ? letters[index]
                                    : '${index + 1}',
                                text: question.options[index],
                                state: _optionState(
                                  state,
                                  index,
                                  question.correctIndex,
                                ),
                                onTap: state.hasChecked
                                    ? null
                                    : () => cubit.selectAnswer(index),
                              ),
                            );
                          }),
                          if (state.hasChecked) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.selected,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.card),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        isCorrect
                                            ? Icons.check_circle_outline_rounded
                                            : Icons.cancel_outlined,
                                        size: 20,
                                        color: AppColors.textPrimary,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Text(
                                        isCorrect ? 'Correct' : 'Incorrect',
                                        style: AppTextStyles.body.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    question.explanation,
                                    style: AppTextStyles.supporting.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (!state.hasChecked) ...[
                    Text(
                      'Choose your answer, then check',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: state.hasChecked
                          ? cubit.nextQuestion
                          : state.selectedIndex != null
                              ? cubit.checkAnswer
                              : null,
                      child: Text(
                        state.hasChecked
                            ? isLastQuestion
                                ? 'See results'
                                : 'Next question'
                            : 'Check answer',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
