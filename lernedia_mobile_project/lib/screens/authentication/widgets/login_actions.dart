import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/generated/app_localizations.dart';

class LoginActions extends StatelessWidget {
  final VoidCallback? onLogin;
  final VoidCallback? onCreateAccount;
  final bool isLoading;

  const LoginActions({
    super.key,
    required this.onLogin,
    required this.onCreateAccount,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppLocalizations.of(context)!.loginSavedReads,
          style: AppTextStyles.supporting,
        ),
        const SizedBox(height: AppSpacing.lg),
        ElevatedButton(
          onPressed: isLoading ? null : onLogin,
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              : Text(AppLocalizations.of(context)!.login),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surface,
            side: BorderSide.none,
          ),
          onPressed: isLoading ? null : onCreateAccount,
          child: Text(AppLocalizations.of(context)!.register),
        ),
      ],
    );
  }
}
