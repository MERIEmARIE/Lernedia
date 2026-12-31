import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';

class WelcomeSection extends StatelessWidget {
  final String? firstName;

  const WelcomeSection({super.key, this.firstName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final greeting = firstName == null || firstName!.isEmpty
        ? l10n.welcomeGreeting
        : l10n.welcomeGreetingNamed(firstName!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: AppTextStyles.heading,
        ),

        const SizedBox(height: AppSpacing.lg),

        Text(
          l10n.homeSubtitle,
          style: AppTextStyles.body.copyWith(
            color: Colors.brown.shade400,
          ),
        ),
      ],
    );
  }
}