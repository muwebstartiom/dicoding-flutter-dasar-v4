import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  final SharedPreferences _pref;

  SharedPreferencesService(this._pref);

  static const _keyIsDarkMode = 'KEY_THEME_MODE';
  static const _keyReminderEnable = 'KEY_REMINDER_ENABLE';

  Future<void> saveThemeSetting(bool isDarkMode) async {
    try {
      await _pref.setBool(_keyIsDarkMode, isDarkMode);
    } catch (e) {
      throw Exception('Shared preferences cannot save the theme setting');
    }
  }

  bool getThemeSetting() {
    return _pref.getBool(_keyIsDarkMode) ?? false;
  }

  Future<void> saveReminderSetting(bool reminderEnable) async {
    try {
      await _pref.setBool(_keyReminderEnable, reminderEnable);
    } catch (e) {
      throw Exception('Shared preferences cannot save the reminder setting');
    }
  }

  bool getReminderSetting() {
    return _pref.getBool(_keyReminderEnable) ?? false;
  }
}
