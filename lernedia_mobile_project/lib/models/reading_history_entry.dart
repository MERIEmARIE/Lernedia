class ReadingHistoryEntry {
  final int id;
  final String title;
  final String articleUrl;
  final String category;
  final int progress;
  final int durationSeconds;
  final DateTime? readAt;

  const ReadingHistoryEntry({
    required this.id,
    required this.title,
    required this.articleUrl,
    required this.category,
    required this.progress,
    required this.durationSeconds,
    this.readAt,
  });

  factory ReadingHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ReadingHistoryEntry(
      id: json['id'] as int,
      title: json['title'] as String? ?? 'Untitled',
      articleUrl: json['article_url'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      readAt: json['read_at'] == null
          ? null
          : DateTime.tryParse(json['read_at'].toString()),
    );
  }
}
