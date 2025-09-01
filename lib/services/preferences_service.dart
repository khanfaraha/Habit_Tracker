import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _kThemeKey = 'isDark';
  static const _kRememberKey = 'rememberMe';
  static const _kEmailKey = 'lastEmail';

  Future<void> setDarkMode(bool value) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kThemeKey, value);
  }

  Future<bool> getDarkMode() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kThemeKey) ?? false;
  }

  Future<void> setRememberMe(bool value) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kRememberKey, value);
  }

  Future<bool> getRememberMe() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kRememberKey) ?? true;
  }

  Future<void> setLastEmail(String email) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kEmailKey, email);
  }

  Future<String?> getLastEmail() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kEmailKey);
  }
}
