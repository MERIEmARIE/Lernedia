import '../../core/network/api_client.dart';

class ReminderApiService {
  final ApiClient _apiClient = ApiClient();

  Future<void> registerDevice({
    required String fcmToken,
    required bool reminderEnabled,
    required String? reminderTime,
  }) async {
    final response = await _apiClient.post(
      '/api/notifications/register/',
      body: {
        'fcm_token': fcmToken,
        'reminder_enabled': reminderEnabled,
        'reminder_time': reminderTime,
        'timezone': 'Africa/Algiers',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to save reminder settings: '
        '${_apiClient.errorMessage(response)}',
      );
    }
  }
}
