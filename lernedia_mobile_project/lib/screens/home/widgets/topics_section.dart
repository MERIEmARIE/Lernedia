
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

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
    return Row(
      children: [
        Expanded(
          child: Text(
            selectedTopics.join('  '),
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
            'Edit topics',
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
