import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../cubits/locale/locale_cubit.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/reminder_preferences_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../authentication/login.dart';
import '../authentication/services/auth_service.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  final UserProfileData profile;

  const SettingsScreen({super.key, required this.profile});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color _dangerBg = Color(0xFFF4E2E4);
  static const Color _dangerBorder = Color(0xFFD9B6BA);
  static const Color _dangerText = Color(0xFF8F3B43);

  final _preferences = ReminderPreferencesService();
  final _notifications = NotificationService.instance;

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _occupationController;
  late final TextEditingController _ageController;
  late final TextEditingController _goalController;

  bool _reminderEnabled = false;
  String _reminderTime = '08:00';
  bool _reminderLoading = true;
  bool _reminderSaving = false;
  bool _profileSaving = false;
  bool _accountActionLoading = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.profile.fullName);
    _emailController = TextEditingController(text: widget.profile.email);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _occupationController = TextEditingController(
      text: widget.profile.occupation,
    );
    _ageController = TextEditingController(text: widget.profile.age);
    _goalController = TextEditingController(text: widget.profile.learningGoal);

    _loadReminderSettings();
  }

  Future<void> _loadReminderSettings() async {
    try {
      final enabled = await _preferences.getEnabled();
      final time = await _preferences.getTime();

      if (!mounted) return;

      setState(() {
        _reminderEnabled = enabled;
        _reminderTime = time;
        _reminderLoading = false;
      });

      try {
        await _notifications.syncReminderSettings(
          enabled: enabled,
          reminderTime: time,
        );
      } catch (error) {
        debugPrint('Could not sync reminder settings: $error');
      }
    } catch (error) {
      debugPrint('Could not load reminder settings: $error');
      if (mounted) {
        setState(() => _reminderLoading = false);
      }
    }
  }

  Future<void> _updateReminderSettings({
    required bool enabled,
    required String time,
  }) async {
    if (_reminderSaving) return;

    final l10n = AppLocalizations.of(context)!;
    final previousEnabled = _reminderEnabled;
    final previousTime = _reminderTime;

    setState(() => _reminderSaving = true);

    try {
      await _preferences.save(enabled: enabled, time: time);

      await _notifications.syncReminderSettings(
        enabled: enabled,
        reminderTime: time,
      );

      if (!mounted) return;

      setState(() {
        _reminderEnabled = enabled;
        _reminderTime = time;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.reminderSaved)));
    } catch (error) {
      await _preferences.save(enabled: previousEnabled, time: previousTime);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reminderSaveError(error.toString()))),
      );
    } finally {
      if (mounted) {
        setState(() => _reminderSaving = false);
      }
    }
  }

  Future<void> _selectReminderTime() async {
    final l10n = AppLocalizations.of(context)!;
    final parts = _reminderTime.split(':');

    final initialTime = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: l10n.chooseDailyLearningTime,
    );

    if (selectedTime == null || !mounted) return;

    final formattedTime =
        '${selectedTime.hour.toString().padLeft(2, '0')}:'
        '${selectedTime.minute.toString().padLeft(2, '0')}';

    await _updateReminderSettings(
      enabled: _reminderEnabled,
      time: formattedTime,
    );
  }

  Future<void> _saveChanges() async {
    if (_profileSaving) return;

    final l10n = AppLocalizations.of(context)!;
    final ageText = _ageController.text.trim();
    int? age;

    if (ageText.isNotEmpty) {
      age = int.tryParse(ageText);

      if (age == null || age < 1 || age > 120) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.validAgeRequired)),
        );
        return;
      }
    }

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.fullNameRequired)));
      return;
    }

    setState(() => _profileSaving = true);

    final result = await AuthService.instance.updateProfile(
      fullName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      occupation: _occupationController.text.trim(),
      age: age,
      clearAge: ageText.isEmpty,
      learningGoal: _goalController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _profileSaving = false);

    if (!result.success || result.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? l10n.profileSaveError)),
      );
      return;
    }

    final updated = UserProfileData.fromAuthUser(result.user!);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.profileUpdated)),
    );

    Navigator.pop(context, updated);
  }

  Future<bool> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title, style: AppTextStyles.title),
        content: Text(message, style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              AppLocalizations.of(ctx)!.cancel,
              style: AppTextStyles.body,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              confirmLabel,
              style: AppTextStyles.button.copyWith(color: _dangerText),
            ),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  Future<void> _logout() async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await _confirmAction(
      title: l10n.logout,
      message: l10n.logoutConfirmation,
      confirmLabel: l10n.logout,
    );

    if (!confirmed || !mounted || _accountActionLoading) return;

    setState(() => _accountActionLoading = true);

    await AuthService.instance.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginScreen.routeName,
      (route) => false,
    );
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await _confirmAction(
      title: l10n.deleteAccount,
      message: l10n.deleteAccountConfirmation,
      confirmLabel: l10n.delete,
    );

    if (!confirmed || !mounted || _accountActionLoading) return;

    setState(() => _accountActionLoading = true);

    final result = await AuthService.instance.deleteAccount();

    if (!mounted) return;

    if (!result.success) {
      setState(() => _accountActionLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? l10n.deleteAccountError),
        ),
      );
      return;
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginScreen.routeName,
      (route) => false,
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.supporting.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            style: AppTextStyles.body.copyWith(
              color: readOnly ? AppColors.textSecondary : null,
            ),
            decoration: readOnly
                ? InputDecoration(
                    filled: true,
                    helperText: l10n.emailCannotBeChanged,
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSection() {
    final l10n = AppLocalizations.of(context)!;
    final currentLanguage = context.watch<LocaleCubit>().state.languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.language.toUpperCase(),
          style: AppTextStyles.label.copyWith(
            letterSpacing: 1.6,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(
          initialValue: currentLanguage,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: [
            DropdownMenuItem(value: 'en', child: Text(l10n.english)),
            DropdownMenuItem(value: 'fr', child: Text(l10n.french)),
            DropdownMenuItem(value: 'ar', child: Text(l10n.arabic)),
          ],
          onChanged: (languageCode) {
            if (languageCode != null) {
              context.read<LocaleCubit>().changeLocale(languageCode);
            }
          },
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  Widget _buildReminderSection() {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dailyLearningReminder,
          style: AppTextStyles.label.copyWith(
            letterSpacing: 1.6,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: Text(
                  l10n.dailyReminder,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.reminderDescription,
                  style: AppTextStyles.supporting,
                ),
                value: _reminderEnabled,
                onChanged:
                    _reminderLoading || _reminderSaving || _accountActionLoading
                    ? null
                    : (value) {
                        _updateReminderSettings(
                          enabled: value,
                          time: _reminderTime,
                        );
                      },
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(l10n.reminderTime, style: AppTextStyles.body),
                subtitle: Text(_reminderTime, style: AppTextStyles.supporting),
                trailing: const Icon(Icons.access_time),
                enabled:
                    !_reminderLoading &&
                    !_reminderSaving &&
                    !_accountActionLoading,
                onTap: _selectReminderTime,
              ),
              if (_reminderLoading || _reminderSaving)
                const LinearProgressIndicator(),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _occupationController.dispose();
    _ageController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.settings,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Center(
              child: SvgPicture.asset(
                'assets/images/Lernedia-logo.svg',
                height: 26,
              ),
            ),
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _profileSaving || _accountActionLoading,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.personalInformation,
                    style: AppTextStyles.label.copyWith(
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildField(
                    label: l10n.fullName,
                    controller: _nameController,
                  ),
                  _buildField(
                    label: l10n.emailAddress,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    readOnly: true,
                  ),
                  _buildField(
                    label: l10n.phoneNumber,
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                  ),
                  _buildField(
                    label: l10n.occupation,
                    controller: _occupationController,
                  ),
                  _buildField(
                    label: l10n.age,
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                  ),
                  _buildField(
                    label: l10n.mainLearningGoal,
                    controller: _goalController,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _profileSaving ? null : _saveChanges,
                      child: _profileSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.saveChanges),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildLanguageSection(),
                  _buildReminderSection(),
                  Text(
                    l10n.account,
                    style: AppTextStyles.label.copyWith(
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _accountActionLoading ? null : _logout,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.surface,
                      ),
                      child: Text(l10n.logout),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    onTap: _accountActionLoading ? null : _deleteAccount,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: _dangerBg,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        border: Border.all(
                          color: _dangerBorder,
                          width: AppSpacing.borderWidth,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.deleteAccount,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                              color: _dangerText,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.deleteAccountDescription,
                            style: AppTextStyles.supporting.copyWith(
                              color: _dangerText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
            if (_accountActionLoading)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}