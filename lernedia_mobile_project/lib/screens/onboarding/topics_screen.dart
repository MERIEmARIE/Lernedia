import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../data/services/local_storage_service.dart';
import '../../models/user_preferences.dart';
import '../home/home_screen.dart';
import 'widgets/onboarding_progress_bar.dart';
import 'widgets/topic_chip.dart';

class TopicsScreen extends StatefulWidget {
  static const routeName = '/topics';

  final bool isEditing;

  const TopicsScreen({super.key, this.isEditing = false});

  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen> {
  final Set<String> _selectedTopics = {'AI', 'Science', 'Psychology'};

  final LocalStorageService _localStorageService = LocalStorageService();

  bool _isLoading = true;
  bool _isSaving = false;

  final List<Map<String, dynamic>> _topics = [
    {'label': 'AI', 'icon': Icons.auto_awesome},
    {'label': 'Science', 'icon': Icons.science_outlined},
    {'label': 'Psychology', 'icon': Icons.psychology_outlined},
    {'label': 'Health', 'icon': Icons.favorite_border},
    {'label': 'History', 'icon': Icons.account_balance_outlined},
    {'label': 'Business', 'icon': Icons.work_outline},
    {'label': 'Philosophy', 'icon': Icons.chat_bubble_outline},
  ];

  @override
  void initState() {
    super.initState();
    _loadSelectedTopics();
  }

  Future<void> _loadSelectedTopics() async {
    final l = AppLocalizations.of(context)!;

    try {
      final preferences = await _localStorageService.getUserPreferences();

      if (!mounted) return;

      if (preferences.selectedTopics.isNotEmpty) {
        setState(() {
          _selectedTopics
            ..clear()
            ..addAll(preferences.selectedTopics);
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.topicsLoadError)));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _toggleTopic(String label) {
    final l = AppLocalizations.of(context)!;

    if (_isLoading || _isSaving) return;

    if (_selectedTopics.contains(label)) {
      setState(() => _selectedTopics.remove(label));
      return;
    }

    if (_selectedTopics.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.topicLimitReached),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _selectedTopics.add(label));
  }

  Future<void> _handleContinue() async {
    final l = AppLocalizations.of(context)!;

    if (_selectedTopics.isEmpty || _isSaving || _isLoading) return;

    setState(() => _isSaving = true);

    try {
      await _localStorageService.saveUserPreferences(
        UserPreferences(selectedTopics: _selectedTopics.toList()),
      );

      if (!mounted) return;

      if (widget.isEditing) {
        Navigator.pop(context, true);
      } else {
        Navigator.pushNamedAndRemoveUntil(
          context,
          HomeScreen.routeName,
          (_) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l.topicsSaveError(e.toString().replaceFirst('Exception: ', '')),
          ),
        ),
      );

      setState(() => _isSaving = false);
    }
  }

  String _topicLabel(String value, AppLocalizations l) {
    switch (value) {
      case 'AI':
        return l.topicAI;
      case 'Science':
        return l.topicScience;
      case 'Psychology':
        return l.topicPsychology;
      case 'Health':
        return l.topicHealth;
      case 'History':
        return l.topicHistory;
      case 'Business':
        return l.topicBusiness;
      case 'Philosophy':
        return l.topicPhilosophy;
      default:
        return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final count = _selectedTopics.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          widget.isEditing ? l.editInterests : l.yourInterests,
          style: AppTextStyles.body.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                  vertical: AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    const OnboardingProgressBar(currentStep: 2),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      l.onboardingStepTwo,
                      style: AppTextStyles.label.copyWith(
                        letterSpacing: 0.8,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(l.topicsHeadline, style: AppTextStyles.heading),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l.topicsDescription,
                      style: AppTextStyles.supporting.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.md,
                        children: _topics.map((topic) {
                          final label = topic['label'] as String;
                          final icon = topic['icon'] as IconData;

                          return TopicChip(
                            label: _topicLabel(label, l),
                            icon: icon,
                            isSelected: _selectedTopics.contains(label),
                            onTap: () => _toggleTopic(label),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        const Icon(
                          Icons.check,
                          size: 18,
                          color: AppColors.action,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          count == 1
                              ? l.topicSelectedSingular
                              : l.topicSelectedPlural(count),
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.action,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: count > 0 && !_isSaving && !_isLoading
                          ? _handleContinue
                          : null,
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              widget.isEditing
                                  ? l.saveTopics
                                  : count == 1
                                  ? l.continueWithOneTopic
                                  : l.continueWithTopics(count),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l.interestsEditable,
                    style: AppTextStyles.supporting.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
