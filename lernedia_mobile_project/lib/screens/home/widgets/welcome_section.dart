import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';

class WelcomeSection extends StatelessWidget {
  final String? firstName;

  const WelcomeSection({super.key, this.firstName});

  @override
  Widget build(BuildContext context) {
    final greeting = firstName == null || firstName!.isEmpty
        ? 'Welcome.'
        : 'Welcome, $firstName.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: AppTextStyles.heading,
        ),

        const SizedBox(height: AppSpacing.lg),

        Text(
          'A new idea is a good place to start.',
          style: AppTextStyles.body.copyWith(
            color: Colors.brown.shade400,
          ),
        ),
      ],
    );
  }
}