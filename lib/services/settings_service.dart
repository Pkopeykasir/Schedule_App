import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String notificationsKey = 'notifications_enabled';

  // Получение состояния
  static Future<bool> notificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(notificationsKey) ?? true;
  }

  // Сохранение состояния
  static Future<void> setNotificationsEnabled(
    bool value,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(notificationsKey, value);
  }
}