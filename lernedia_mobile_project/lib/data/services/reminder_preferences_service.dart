
import 'package:shared_preferences/shared_preferences.dart';

class ReminderPreferencesService {
  static const String _enabledKey = 'daily_reminder_enabled';
  static const String _timeKey = 'daily_reminder_time';

  Future<bool> getEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? false;
  }

  Future<String> getTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_timeKey) ?? '08:00';
  }

  Future<void> save({
    required bool enabled,
    required String time,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_enabledKey, enabled);
    await prefs.setString(_timeKey, time);
  }
}

