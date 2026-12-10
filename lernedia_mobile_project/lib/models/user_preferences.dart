
class UserPreferences {
  final List<String> selectedTopics;

  const UserPreferences({
    this.selectedTopics = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'selectedTopics': selectedTopics,
    };
  }

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      selectedTopics:
          List<String>.from(json['selectedTopics'] ?? []),
    );
  }
}


