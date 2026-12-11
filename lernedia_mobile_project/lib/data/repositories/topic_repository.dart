class TopicRecord {
  final int id;
  final int? serverId;
  final String name;
  final String description;

  const TopicRecord({
    required this.id,
    this.serverId,
    required this.name,
    this.description = '',
  });
}

abstract class TopicRepository {
  Future<List<TopicRecord>> getTopics();
  Future<void> replaceTopics(List<Map<String, dynamic>> topics);

  Future<List<String>> getSelectedTopics(int djangoUserId);
  Future<void> replaceSelectedTopics(
    int djangoUserId,
    List<int> topicIds,
  );
}
