import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/quiz_question.dart';

class QuizResultScreen extends StatelessWidget {
  final List<QuizQuestion> questions;
  final List<bool> results;
  final String screenTitle;
  final String lessonSubtitle;
  final Map<String, dynamic>? submissionResult;

  const QuizResultScreen({
    super.key,
    required this.questions,
    required this.results,
    required this.screenTitle,
    required this.lessonSubtitle,
    this.submissionResult,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localCorrectCount = results.where((r) => r).length;
    final correctCount =
        submissionResult?['score'] as int? ?? localCorrectCount;
    final total =
        submissionResult?['total_questions'] as int? ?? questions.length;
    final percent = submissionResult?['percentage'] as int? ??
        (total == 0 ? 0 : ((correctCount / total) * 100).round());

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.quizSummary,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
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
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Column(
                  children: [
                    SvgPicture.asset(
                      'assets/images/Lernedia-logo.svg',
                      height: 56,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.quizComplete,
                      style: AppTextStyles.label.copyWith(
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.quizResult, style: AppTextStyles.montserratHeading),
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xl,
                  horizontal: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.selected,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Column(
                  children: [
                    Text(
                      '$correctCount / $total',
                      style: AppTextStyles.montserratScore,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.percentCorrect(percent),
                      style: AppTextStyles.supporting.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: Text(l10n.backToHome),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}