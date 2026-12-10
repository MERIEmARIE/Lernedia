import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/services/saved_articles_service.dart';
import '../../models/artilce.dart';
import 'library_state.dart';

class LibraryCubit extends Cubit<LibraryState> {
  final SavedArticlesService _savedArticlesService;

  LibraryCubit(this._savedArticlesService)
      : super(const LibraryState());

  Future<void> loadArticles() async {
    emit(state.copyWith(status: LibraryStatus.loading));

    try {
      final articles =
          await _savedArticlesService.getSavedArticles();

      emit(LibraryState(
        status: LibraryStatus.success,
        articles: articles,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LibraryStatus.failure,
        errorMessage: 'Could not load saved articles.',
      ));
    }
  }

  Future<void> saveArticle(Article article) async {
    try {
      await _savedArticlesService.saveArticle(article);
      await loadArticles();
    } catch (e) {
      emit(state.copyWith(
        status: LibraryStatus.failure,
        errorMessage: 'Could not save this article.',
      ));
    }
  }

  Future<void> removeArticle(String articleTitle) async {
    try {
      await _savedArticlesService.removeArticle(articleTitle);
      await loadArticles();
    } catch (e) {
      emit(state.copyWith(
        status: LibraryStatus.failure,
        errorMessage: 'Could not remove this article.',
      ));
    }
  }
}