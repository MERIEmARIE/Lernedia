class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://77.216.224.127',
  );

  static const String accounts = '$baseUrl/api/accounts';
  static const String articles = '$baseUrl/api/articles';
  static const String quizzes = '$baseUrl/api/quizzes';
  static const String notifications = '$baseUrl/api/notifications';
}
