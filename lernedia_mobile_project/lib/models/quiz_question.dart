class QuizQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String revisitTitle;
  final String revisitSummary;

  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.revisitTitle,
    required this.revisitSummary,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      prompt: json['prompt'] as String,
      options: List<String>.from(json['options'] as List),
      correctIndex: json['correctIndex'] as int,
      explanation: json['explanation'] as String,
      revisitTitle: json['revisitTitle'] as String? ?? '',
      revisitSummary: json['revisitSummary'] as String? ?? '',
    );
  }
}
