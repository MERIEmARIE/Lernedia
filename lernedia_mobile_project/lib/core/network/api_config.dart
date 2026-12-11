class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.85.222.115:8000',
  );

  static const String accounts = '$baseUrl/api/accounts';
  static const String articles = '$baseUrl/api/articles';
  static const String quizzes = '$baseUrl/api/quizzes';
  static const String notifications = '$baseUrl/api/notifications';
}
