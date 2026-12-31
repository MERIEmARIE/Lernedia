import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/services/saved_articles_service.dart';
import '../../cubits/library/library_cubit.dart';
import '../../cubits/library/library_state.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/widgets/home_bottom_navigation.dart';
import '../articles/article_reader_screen.dart';
import '../profile/profile_screen.dart';
import 'widgets/library_header.dart';
import 'widgets/library_topic_filters.dart';
import '../../models/artilce.dart';
import 'widgets/library_search_bar.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late final LibraryCubit _libraryCubit;

  String _searchQuery = '';
  String _selectedTopic = 'All';

  final List<String> _topics = [
    'All',
    'Science',
    'Psychology',
    'Technology',
    'General',
  ];

  @override
  void initState() {
    super.initState();

    _libraryCubit = LibraryCubit(SavedArticlesService());
    _libraryCubit.loadArticles();
  }

  @override
  void dispose() {
    _libraryCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider.value(
      value: _libraryCubit,
      child: BlocBuilder<LibraryCubit, LibraryState>(
        builder: (context, state) {
          final filteredArticles = state.articles.where((article) {
            final matchesSearch = article.title.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                );

            final matchesTopic = _selectedTopic == 'All' ||
                article.category.toLowerCase() ==
                    _selectedTopic.toLowerCase();

            return matchesSearch && matchesTopic;
          }).toList();

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.yourLibrary),
              centerTitle: false,
            ),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LibraryHeader(),

                    const SizedBox(height: 24),

                    LibrarySearchBar(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),

                    LibraryTopicFilters(
                      topics: _topics,
                      selectedTopic: _selectedTopic,
                      onSelected: (topic) {
                        setState(() {
                          _selectedTopic = topic;
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    Expanded(
                      child: _buildArticleList(
                        state,
                        filteredArticles,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: HomeBottomNavigation(
              currentIndex: 1,
              onTap: (index) {
                if (index == 0) {
                  Navigator.pop(context);
                } else if (index == 2) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProfileScreen(),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildArticleList(
    LibraryState state,
    List<Article> articles,
  ) {
    final l10n = AppLocalizations.of(context)!;

    if (state.status == LibraryStatus.loading ||
        state.status == LibraryStatus.initial) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (state.status == LibraryStatus.failure) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              state.errorMessage ?? l10n.error,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _libraryCubit.loadArticles(),
              child: Text(l10n.tryAgain),
            ),
          ],
        ),
      );
    }

    if (articles.isEmpty) {
      return Center(
        child: Text(
          state.articles.isEmpty
              ? l10n.noSavedArticles
              : l10n.noArticlesFound,
        ),
      );
    }

    return ListView.builder(
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: article.imageUrl != null
                ? Image.network(
                    article.imageUrl!,
                    width: 65,
                    height: 65,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.image_outlined);
                    },
                  )
                : const Icon(Icons.image_outlined),
            title: Text(article.title),
            subtitle: Text(
              article.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              onPressed: () {
                _libraryCubit.removeArticle(article.title);
              },
              icon: const Icon(Icons.bookmark),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ArticleReaderScreen(
                    article: article,
                    category: 'Saved',
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}