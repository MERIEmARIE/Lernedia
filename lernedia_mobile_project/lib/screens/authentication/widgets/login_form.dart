import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../validators/auth_validators.dart';

class LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool enabled;
  final VoidCallback onTogglePasswordVisibility;
  final VoidCallback onForgotPassword;

  const LoginForm({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePasswordVisibility,
    required this.onForgotPassword,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTextStyles.label.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.emailAddress, style: labelStyle),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: emailController,
            enabled: enabled,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            style: AppTextStyles.body,
            validator: (value) => AuthValidators.emailLocalized(context, value),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.enterEmail,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Text(AppLocalizations.of(context)!.password, style: labelStyle),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: passwordController,
            enabled: enabled,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            style: AppTextStyles.body,
            validator: (value) =>
                AuthValidators.passwordLocalized(context, value),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.enterPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: onTogglePasswordVisibility,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          GestureDetector(
            onTap: onForgotPassword,
            child: Text(
              AppLocalizations.of(context)!.forgotPassword,
              style: AppTextStyles.label.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
