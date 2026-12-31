import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/topic_localizer.dart';
import '../../../l10n/generated/app_localizations.dart';

class TopicsSection extends StatelessWidget {
  final List<String> selectedTopics;
  final VoidCallback onEdit;

  const TopicsSection({
    super.key,
    required this.selectedTopics,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localizedTopics = selectedTopics
        .map((topic) => localizeTopic(topic, l10n))
        .join('  ');

    return Row(
      children: [
        Expanded(
          child: Text(
            localizedTopics,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.supporting.copyWith(
              color: AppColors.action,
            ),
          ),
        ),

        TextButton(
          onPressed: onEdit,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.action,
            padding: const EdgeInsets.only(left: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            l10n.editTopics,
            style: AppTextStyles.supporting.copyWith(
              color: AppColors.action,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}