import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../validators/auth_validators.dart';

class RegisterForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController phoneController;
  final bool obscurePassword;
  final bool enabled;
  final String passwordHelperText;
  final bool isPasswordStrong;
  final VoidCallback onTogglePasswordVisibility;

  const RegisterForm({
    super.key,
    required this.formKey,
    required this.fullNameController,
    required this.emailController,
    required this.passwordController,
    required this.phoneController,
    required this.obscurePassword,
    required this.enabled,
    required this.passwordHelperText,
    required this.isPasswordStrong,
    required this.onTogglePasswordVisibility,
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
          // ── Full Name ─────────────────────────────────────────────
          Text(AppLocalizations.of(context)!.fullName, style: labelStyle),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: fullNameController,
            enabled: enabled,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            style: AppTextStyles.body,
            validator: (value) =>
                AuthValidators.fullNameLocalized(context, value),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.enterFullName,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Email ─────────────────────────────────────────────────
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
              hintText: AppLocalizations.of(context)!.enterEmailAddress,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Password ──────────────────────────────────────────────
          Text(AppLocalizations.of(context)!.password, style: labelStyle),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: passwordController,
            enabled: enabled,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            style: AppTextStyles.body,
            validator: (value) =>
                AuthValidators.newPasswordLocalized(context, value),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.enterNewPassword,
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
          if (passwordHelperText.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              passwordHelperText,
              style: AppTextStyles.supporting.copyWith(
                color: isPasswordStrong
                    ? Colors.green.shade700
                    : AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),

          // ── Phone Number ──────────────────────────────────────────
          Text(AppLocalizations.of(context)!.phoneNumber, style: labelStyle),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: phoneController,
            enabled: enabled,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumber],
            style: AppTextStyles.body,
            validator: (value) =>
                AuthValidators.phoneNumberLocalized(context, value),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.enterPhoneNumber,
              helperText: AppLocalizations.of(context)!.phoneSecurityHelper,
            ),
          ),
        ],
      ),
    );
  }
}
