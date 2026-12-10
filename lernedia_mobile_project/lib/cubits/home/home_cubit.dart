import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/services/article_service.dart';
import '../../data/services/local_storage_service.dart';
import '../../models/user_preferences.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final ArticleService _articleService;
  final LocalStorageService _localStorageService;

  HomeCubit(this._articleService, this._localStorageService)
    : super(const HomeState());

  Future<void> loadArticle() async {
    try {
      final preferences = await _localStorageService.getUserPreferences();

      final topics = preferences.selectedTopics.isEmpty
          ? ['Science']
          : preferences.selectedTopics;

      emit(HomeState(status: HomeStatus.loading, selectedTopics: topics));

      final random = Random();
      final selectedTopic = topics[random.nextInt(topics.length)];

      final article = await _articleService.fetchRandomArticleForTopic(
        selectedTopic,
      );

      emit(
        HomeState(
          status: HomeStatus.success,
          article: article,
          selectedTopics: topics,
          articleCategory: selectedTopic,
        ),
      );
    } catch (e) {
      emit(
        HomeState(
          status: HomeStatus.failure,
          errorMessage: 'Could not load the article.',
          selectedTopics: state.selectedTopics,
        ),
      );
    }
  }

  Future<void> updateTopics(List<String> topics) async {
    await _localStorageService.saveUserPreferences(
      UserPreferences(selectedTopics: topics),
    );

    await loadArticle();
  }
}
