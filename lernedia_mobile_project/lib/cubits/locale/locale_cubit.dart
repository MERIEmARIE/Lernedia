
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  static const String _languageKey = 'app_language';

  static const List<String> supportedLanguages = [
    'en',
    'fr',
    'ar',
  ];

  LocaleCubit() : super(const Locale('en')) {
    loadSavedLocale();
  }

  Future<void> loadSavedLocale() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedLanguage = preferences.getString(_languageKey);

      if (savedLanguage != null &&
          supportedLanguages.contains(savedLanguage)) {
        emit(Locale(savedLanguage));
      }
    } catch (error) {
      debugPrint('Could not load saved language: $error');
    }
  }

  Future<void> changeLocale(String languageCode) async {
    if (!supportedLanguages.contains(languageCode)) return;

    emit(Locale(languageCode));

    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_languageKey, languageCode);
    } catch (error) {
      debugPrint('Could not save selected language: $error');
    }
  }
}
