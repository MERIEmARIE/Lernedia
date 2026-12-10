import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class LernediaLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final TextStyle? wordmarkStyle;

  const LernediaLogo({
    super.key,
    this.size = 80,
    this.showWordmark = false,
    this.wordmarkStyle,
  });

  @override
  Widget build(BuildContext context) {
    final logo = SvgPicture.asset(
      'assets/images/Lernedia-logo.svg',
      height: size,
      width: size,
    );
    if (!showWordmark) return logo;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        logo,
        const SizedBox(width: AppSpacing.sm),
        Text(
          'Lernedia',
          style: wordmarkStyle ??
              AppTextStyles.heading.copyWith(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
        ),
      ],
    );
  }
}