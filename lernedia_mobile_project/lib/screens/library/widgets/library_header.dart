
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class LibraryHeader extends StatelessWidget {
  const LibraryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your library.',
          style: AppTextStyles.heading.copyWith(
            color: AppColors.plumInk,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'All your saved discoveries, in one place.',
          style: AppTextStyles.supporting.copyWith(
            color: AppColors.action,
          ),
        ),
      ],
    );
  }
}
