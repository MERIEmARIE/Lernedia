class Article {
  final int? savedId;
  final String title;
  final String summary;
  final String? imageUrl;
  final String articleUrl;
  final String category;

  const Article({
    this.savedId,
    required this.title,
    required this.summary,
    this.imageUrl,
    required this.articleUrl,
    this.category = 'General',
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    final thumbnail = json['thumbnail'] as Map<String, dynamic>?;
    final contentUrls = json['content_urls'] as Map<String, dynamic>?;
    final desktop = contentUrls?['desktop'] as Map<String, dynamic>?;

    return Article(
      title: json['title'] as String? ?? 'Untitled',
      summary: json['extract'] as String? ?? '',
      imageUrl: thumbnail?['source'] as String?,
      articleUrl: desktop?['page'] as String? ?? '',
    );
  }

  factory Article.fromSavedJson(Map<String, dynamic> json) {
    return Article(
      savedId: json['id'] as int?,
      title: json['title'] as String? ?? 'Untitled',
      summary: json['summary'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      articleUrl: json['article_url'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
    );
  }
}

class ArticleSection {
  final String heading;
  final String content;

  const ArticleSection({required this.heading, required this.content});
}
