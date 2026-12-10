import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/generated/app_localizations.dart';

class RegisterActions extends StatelessWidget {
  final VoidCallback? onRegister;
  final VoidCallback? onGoToLogin;
  final bool isLoading;

  const RegisterActions({
    super.key,
    required this.onRegister,
    required this.onGoToLogin,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          onPressed: isLoading ? null : onRegister,
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              : Text(AppLocalizations.of(context)!.register),
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Text.rich(
            TextSpan(
              text: AppLocalizations.of(context)!.alreadyLearner,
              style: AppTextStyles.supporting,
              children: [
                TextSpan(
                  text: AppLocalizations.of(context)!.login,
                  style: AppTextStyles.supporting.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = isLoading ? null : onGoToLogin,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
