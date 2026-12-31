import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/generated/app_localizations.dart';
import '../authentication/services/auth_service.dart';
import '../authentication/login.dart';
import 'settings_screen.dart';
import '../home/home_screen.dart';
import '../home/widgets/home_bottom_navigation.dart';
import '../library/library_screen.dart';

class UserProfileData {
  final String fullName;
  final String email;
  final String phone;
  final String occupation;
  final String age;
  final String learningGoal;

  const UserProfileData({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.occupation,
    required this.age,
    required this.learningGoal,
  });

  factory UserProfileData.fromAuthUser(AuthUser user) {
    return UserProfileData(
      fullName: user.fullName,
      email: user.email,
      phone: user.phoneNumber,
      occupation: user.occupation,
      age: user.age?.toString() ?? '',
      learningGoal: user.learningGoal,
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfileData? _profile;
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _hasError = false;
      });
    }

    final user = await AuthService.instance.currentUser();

    if (!mounted) return;

    if (user == null) {
      setState(() {
        _loading = false;
        _hasError = true;
      });
      return;
    }

    setState(() {
      _profile = UserProfileData.fromAuthUser(user);
      _loading = false;
    });
  }

  Future<void> _openSettings() async {
    final profile = _profile;
    if (profile == null) return;

    await Navigator.push<UserProfileData>(
      context,
      MaterialPageRoute(builder: (_) => SettingsScreen(profile: profile)),
    );

    if (mounted) {
      await _loadProfile();
    }
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    bool isLast = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value.isEmpty ? l10n.notProvided : value,
            style: AppTextStyles.body,
          ),
        ],
      ),
    );
  }

  Widget _buildProfile(UserProfileData profile) {
    final l10n = AppLocalizations.of(context)!;
    final displayName =
        profile.fullName.isEmpty ? l10n.defaultUser : profile.fullName;

    final about = [
      if (profile.occupation.isNotEmpty) profile.occupation,
      if (profile.age.isNotEmpty) l10n.yearsOld(profile.age),
    ].join(' · ');

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.lg,
        ),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.mauve,
                      AppColors.action,
                      AppColors.plumInk,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.mauve.withValues(alpha: 0.35),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.background,
                  ),
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.selected,
                    child: Text(
                      displayName[0].toUpperCase(),
                      style: AppTextStyles.montserratTitle.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  displayName,
                  style: AppTextStyles.montserratHeading,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.personalInformation,
            style: AppTextStyles.label.copyWith(
              letterSpacing: 1.6,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: AppColors.border,
                width: AppSpacing.borderWidth,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(label: l10n.fullName, value: profile.fullName),
                _buildInfoRow(label: l10n.email, value: profile.email),
                _buildInfoRow(label: l10n.phone, value: profile.phone),
                _buildInfoRow(label: l10n.aboutYouLabel, value: about),
                _buildInfoRow(
                  label: l10n.learningGoal,
                  value: profile.learningGoal,
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
            label: Text(l10n.updateSettings),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.yourProfile,
          style: AppTextStyles.montserratBody.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Center(
            child: SvgPicture.asset(
              'assets/images/Lernedia-logo.svg',
              height: 26,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.action),
            onPressed: _openSettings,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 42,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.profileLoadError,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      onPressed: _loadProfile,
                      child: Text(l10n.tryAgain),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          LoginScreen.routeName,
                          (route) => false,
                        );
                      },
                      child: Text(l10n.goToLogin),
                    ),
                  ],
                ),
              ),
            )
          : _profile == null
          ? const SizedBox.shrink()
          : _buildProfile(_profile!),
      bottomNavigationBar: HomeBottomNavigation(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LibraryScreen()),
            );
          }
        },
      ),
    );
  }
}