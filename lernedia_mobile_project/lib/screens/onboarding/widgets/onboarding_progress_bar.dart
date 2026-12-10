import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class OnboardingProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const OnboardingProgressBar({
    super.key,
    required this.currentStep,
    this.totalSteps = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final isActive = index < currentStep;
        final isLast = index == totalSteps - 1;

        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: isLast ? 0 : 8),
            decoration: BoxDecoration(
              color: isActive ? AppColors.action : AppColors.blushDark,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
