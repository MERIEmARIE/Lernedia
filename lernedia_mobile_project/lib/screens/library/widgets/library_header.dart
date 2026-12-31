
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/generated/app_localizations.dart';

class LibraryHeader extends StatelessWidget {
  const LibraryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.yourLibraryHeading,
          style: AppTextStyles.heading.copyWith(
            color: AppColors.plumInk,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.librarySubtitle,
          style: AppTextStyles.supporting.copyWith(
            color: AppColors.action,
          ),
        ),
      ],
    );
  }
}
