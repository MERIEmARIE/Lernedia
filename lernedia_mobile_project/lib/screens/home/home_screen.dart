import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/services/article_service.dart';
import '../../data/services/local_storage_service.dart';

import '../../cubits/home/home_cubit.dart';
import '../../cubits/home/home_state.dart';

import '../authentication/services/auth_service.dart';

import 'widgets/home_header.dart';
import 'widgets/welcome_section.dart';
import 'widgets/random_article_button.dart';
import 'widgets/topics_section.dart';
import 'widgets/article_preview_card.dart';
import 'widgets/home_bottom_navigation.dart';
import 'widgets/article_loading_animation.dart';
import 'widgets/article_error_animation.dart';

import '../articles/article_reader_screen.dart';
import '../library/library_screen.dart';
import '../profile/profile_screen.dart';
import '../onboarding/topics_screen.dart';
import '../../l10n/generated/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeCubit _homeCubit;

  String? _firstName;

  @override
  void initState() {
    super.initState();

    _homeCubit = HomeCubit(ArticleService(), LocalStorageService());

    _homeCubit.loadArticle();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.instance.currentUser();

    if (!mounted) return;

    final fullName = user?.fullName ?? '';

    final first = fullName.trim().isEmpty
        ? null
        : fullName.trim().split(RegExp(r'\s+')).first;

    setState(() {
      _firstName = first;
    });
  }

  @override
  void dispose() {
    _homeCubit.close();
    super.dispose();
  }

  void _showComingSoon() {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.featureComingSoon)),
    );
  }

  Future<void> _editTopics() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TopicsScreen(isEditing: true)),
    );

    if (updated == true && mounted) {
      await _homeCubit.loadArticle();
    }
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

  void _openLibrary() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LibraryScreen()),
    );
  }

  void _handleNavigation(int index) {
    if (index == 0) return;

    if (index == 1) {
      _openLibrary();
      return;
    }

    if (index == 2) {
      _openProfile();
      return;
    }

    _showComingSoon();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _homeCubit,
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HomeHeader(),

                    const SizedBox(height: AppSpacing.xl),

                    WelcomeSection(firstName: _firstName),

                    const SizedBox(height: AppSpacing.xl),

                    RandomArticleButton(
                      onPressed: () {
                        context.read<HomeCubit>().loadArticle();
                      },
                      isLoading: state.status == HomeStatus.loading,
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    TopicsSection(
                      selectedTopics: state.selectedTopics,
                      onEdit: _editTopics,
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    if (state.status == HomeStatus.loading ||
                        state.status == HomeStatus.initial)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: ArticleLoadingAnimation(),
                        ),
                      )
                    else if (state.status == HomeStatus.failure)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: ArticleErrorAnimation(
                            onRetry: () {
                              context.read<HomeCubit>().loadArticle();
                            },
                          ),
                        ),
                      )
                    else if (state.status == HomeStatus.success &&
                        state.article != null)
                      ArticlePreviewCard(
                        imageUrl: state.article!.imageUrl ?? '',
                        category: state.articleCategory ?? 'General',
                        title: state.article!.title,
                        description: state.article!.summary,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ArticleReaderScreen(
                                article: state.article!,
                                category: state.articleCategory ?? 'General',
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: HomeBottomNavigation(
              currentIndex: 0,
              onTap: _handleNavigation,
            ),
          );
        },
      ),
    );
  }
}
