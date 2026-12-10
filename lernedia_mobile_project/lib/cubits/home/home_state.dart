import '../../models/artilce.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState {
  final HomeStatus status;
  final Article? article;
  final String? errorMessage;
  final List<String> selectedTopics;
  final String? articleCategory;

  const HomeState({
    this.status = HomeStatus.initial,
    this.article,
    this.errorMessage,
    this.selectedTopics = const [],
    this.articleCategory,
  });
}
