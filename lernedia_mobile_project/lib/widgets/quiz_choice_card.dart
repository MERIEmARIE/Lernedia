import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

enum QuizChoiceState { unselected, selected, correct, incorrect }

class QuizChoiceCard extends StatelessWidget {
  final String letter;
  final String text;
  final QuizChoiceState state;
  final VoidCallback? onTap;

  const QuizChoiceCard({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    this.onTap,
  });
  
  static const Color _correctFill = Color(0xFFDCEAD9);
  static const Color _correctBorder = Color(0xFF3E6B48);
  static const Color _incorrectFill = Color(0xFFE8B8B8);
  static const Color _incorrectBorder = Color(0xFF8F3B43);

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = AppColors.surface;
    Color borderColor = AppColors.border;
    Color accentColor = AppColors.textPrimary;
    IconData? trailingIcon;

    switch (state) {
      case QuizChoiceState.unselected:
        break;
      case QuizChoiceState.selected:
        backgroundColor = AppColors.selected;
        borderColor = AppColors.primary;
        accentColor = AppColors.primary;
        break;
      case QuizChoiceState.correct:
        backgroundColor = _correctFill;
        borderColor = _correctBorder;
        accentColor = _correctBorder;
        trailingIcon = Icons.check_circle_outline_rounded;
        break;
      case QuizChoiceState.incorrect:
        backgroundColor = _incorrectFill;
        borderColor = _incorrectBorder;
        accentColor = _incorrectBorder;
        trailingIcon = Icons.cancel_outlined;
        break;
    }

    final bool isHighlighted = state != QuizChoiceState.unselected;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(
            color: borderColor,
            width: isHighlighted ? 1.4 : AppSpacing.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isHighlighted ? accentColor : AppColors.border,
                ),
              ),
              child: Text(
                letter,
                style: AppTextStyles.label.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isHighlighted ? accentColor : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.body.copyWith(
                  color: state == QuizChoiceState.correct
                      ? _correctBorder
                      : AppColors.textPrimary,
                ),
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Icon(trailingIcon, size: 20, color: accentColor),
            ],
          ],
        ),
      ),
    );
  }
}