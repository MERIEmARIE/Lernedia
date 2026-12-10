import '../../models/artilce.dart';

enum LibraryStatus {
  initial,
  loading,
  success,
  failure,
}

class LibraryState {
  final LibraryStatus status;
  final List<Article> articles;
  final String? errorMessage;

  const LibraryState({
    this.status = LibraryStatus.initial,
    this.articles = const [],
    this.errorMessage,
  });

  LibraryState copyWith({
    LibraryStatus? status,
    List<Article>? articles,
    String? errorMessage,
  }) {
    return LibraryState(
      status: status ?? this.status,
      articles: articles ?? this.articles,
      errorMessage: errorMessage,
    );
  }
}