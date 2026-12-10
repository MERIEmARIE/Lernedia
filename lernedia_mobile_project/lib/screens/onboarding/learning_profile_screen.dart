import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/generated/app_localizations.dart';
import '../authentication/services/auth_service.dart';
import 'widgets/onboarding_progress_bar.dart';
import 'widgets/info_card.dart';
import 'topics_screen.dart';

class LearningProfileScreen extends StatefulWidget {
  static const routeName = '/onboarding/profile';

  const LearningProfileScreen({super.key});

  @override
  State<LearningProfileScreen> createState() => _LearningProfileScreenState();
}

class _LearningProfileScreenState extends State<LearningProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();

  String? _occupation;
  String? _learningGoal;
  String? _firstName;
  bool _isSaving = false;

  final List<String> _occupations = [
    'Product designer',
    'Software Engineer',
    'Student',
    'Teacher',
    'Healthcare',
    'Other',
  ];

  final List<String> _goals = [
    'Broaden my perspective',
    'Advance my career',
    'Learn a new skill',
    'Just for fun',
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.instance.currentUser();

    if (!mounted) return;

    final fullName = user?.fullName ?? '';
    final first = fullName.trim().isEmpty
        ? null
        : fullName.trim().split(' ').first;

    setState(() => _firstName = first);
  }

  Future<void> _handleContinue() async {
    final l = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final ageText = _ageController.text.trim();
    final age = ageText.isEmpty ? null : int.tryParse(ageText);

    if (ageText.isNotEmpty && (age == null || age < 1 || age > 120)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.invalidAge)));
      return;
    }

    setState(() => _isSaving = true);

    final result = await AuthService.instance.updateProfile(
      occupation: _occupation,
      age: age,
      learningGoal: _learningGoal,
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? l.profileSaveError)),
      );
      return;
    }

    Navigator.pushNamed(context, TopicsScreen.routeName);
  }

  String _occupationLabel(String value, AppLocalizations l) {
    switch (value) {
      case 'Product designer':
        return l.occupationProductDesigner;
      case 'Software Engineer':
        return l.occupationSoftwareEngineer;
      case 'Student':
        return l.occupationStudent;
      case 'Teacher':
        return l.occupationTeacher;
      case 'Healthcare':
        return l.occupationHealthcare;
      default:
        return l.occupationOther;
    }
  }

  String _goalLabel(String value, AppLocalizations l) {
    switch (value) {
      case 'Broaden my perspective':
        return l.goalBroadenPerspective;
      case 'Advance my career':
        return l.goalAdvanceCareer;
      case 'Learn a new skill':
        return l.goalNewSkill;
      default:
        return l.goalForFun;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          l.yourLearningProfile,
          style: AppTextStyles.body.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.md,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                const OnboardingProgressBar(currentStep: 1),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l.onboardingStepOne,
                  style: AppTextStyles.label.copyWith(
                    letterSpacing: 0.8,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l.aboutYou(_firstName ?? l.friend),
                  style: AppTextStyles.heading,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l.profileIntro,
                  style: AppTextStyles.supporting.copyWith(height: 1.5),
                ),
                const SizedBox(height: AppSpacing.xl),

                Text(l.occupation, style: AppTextStyles.formLabel),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _occupation,
                  hint: Text(l.selectOccupation),
                  isExpanded: true,
                  icon: const Icon(
                    Icons.expand_more,
                    color: AppColors.textSecondary,
                  ),
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                  ),
                  items: _occupations.map((item) {
                    return DropdownMenuItem<String>(
                      value: item,
                      child: Text(_occupationLabel(item, l)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _occupation = value);
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                Text(l.age, style: AppTextStyles.formLabel),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(hintText: l.enterYourAge),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }

                    final age = int.tryParse(value.trim());

                    if (age == null || age < 1 || age > 120) {
                      return l.validAgeRequired;
                    }

                    return null;
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                Text(l.mainLearningGoal, style: AppTextStyles.formLabel),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _learningGoal,
                  hint: Text(l.selectGoal),
                  isExpanded: true,
                  icon: const Icon(
                    Icons.expand_more,
                    color: AppColors.textSecondary,
                  ),
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                  ),
                  items: _goals.map((item) {
                    return DropdownMenuItem<String>(
                      value: item,
                      child: Text(_goalLabel(item, l)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _learningGoal = value);
                  },
                ),

                const SizedBox(height: AppSpacing.xl),

                InfoCard(
                  title: l.onboardingInfoTitle,
                  body: l.onboardingInfoBody,
                ),

                const SizedBox(height: AppSpacing.xxl),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _handleContinue,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.continueLabel),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                Center(
                  child: Text(
                    l.profileDetailsEditable,
                    style: AppTextStyles.supporting.copyWith(fontSize: 12),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
