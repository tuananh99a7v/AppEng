import 'package:shared_preferences/shared_preferences.dart';

/// Wrapper cho SharedPreferences, dùng cho dữ liệu không nhạy cảm
/// (theme, ngôn ngữ, cờ onboarding...).
class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const themeModeKey = 'theme_mode';
  static const localeKey = 'locale';

  String? getString(String key) => _prefs.getString(key);

  Future<bool> setString(String key, String value) => _prefs.setString(key, value);

  bool? getBool(String key) => _prefs.getBool(key);

  Future<bool> setBool(String key, {required bool value}) => _prefs.setBool(key, value);

  Future<bool> remove(String key) => _prefs.remove(key);
}
