
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/topic_localizer.dart';
import '../../../l10n/generated/app_localizations.dart';

class LibraryTopicFilters extends StatelessWidget {
  final List<String> topics;
  final String selectedTopic;
  final ValueChanged<String> onSelected;

  const LibraryTopicFilters({
    super.key,
    required this.topics,
    required this.selectedTopic,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: topics.length,
        separatorBuilder: (_, index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final topic = topics[index];
          final isSelected = topic == selectedTopic;

          return ChoiceChip(
            label: Text(localizeTopic(topic, l10n)),
            selected: isSelected,
            onSelected: (_) => onSelected(topic),
            selectedColor: AppColors.action,
            backgroundColor: AppColors.white,
            labelStyle: TextStyle(
              color: isSelected ? AppColors.white : AppColors.action,
              fontWeight: FontWeight.w500,
            ),
            side: BorderSide(
              color: isSelected
                  ? AppColors.action
                  : AppColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}
