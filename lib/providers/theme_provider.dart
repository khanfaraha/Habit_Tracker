import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/preferences_service.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';

class ThemeProvider extends ChangeNotifier {
  final _prefs = PreferencesService();
  final _fs = FirestoreService();

  ThemeMode themeMode = ThemeMode.system;
  bool isDark = false;
  String? _uid;

  ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorSchemeSeed: const Color(0xFF6750A4),
    brightness: Brightness.light,
    textTheme: GoogleFonts.interTextTheme(),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      titleSpacing: 0,
      toolbarHeight: 56,
    ),
    chipTheme: ChipThemeData(
      labelStyle: TextStyle(fontSize: 14),
    ),
  );

  ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    colorSchemeSeed: const Color(0xFF6750A4),
    brightness: Brightness.dark,
    textTheme: GoogleFonts.interTextTheme(ThemeData(brightness: Brightness.dark).textTheme),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      titleSpacing: 0,
      toolbarHeight: 56,
    ),
    chipTheme: ChipThemeData(
      labelStyle: TextStyle(fontSize: 14),
    ),
  );

  void bind(AuthProvider auth) {
    final uid = auth.user?.uid;
    if (_uid == uid) return;
    _uid = uid;
    if (uid != null) {
      _fs.userStream(uid).listen((doc) {
        final data = doc.data();
        if (data != null && data['darkMode'] != null) {
          setDarkMode(data['darkMode'], saveRemote: false);
        }
      });
    }
  }

  Future<void> load() async {
    isDark = await _prefs.getDarkMode();
    themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value, {bool saveRemote = true}) async {
    isDark = value;
    themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    await _prefs.setDarkMode(value);
    if (saveRemote && _uid != null) {
      await _fs.setUser(_uid!, {'darkMode': value});
    }
    notifyListeners();
  }
}
