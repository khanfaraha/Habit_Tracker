import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/preferences_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final PreferencesService _prefs = PreferencesService();

  User? user;
  bool loading = false;
  String? error;
  bool rememberMe = true;

  void init() async {
    rememberMe = await _prefs.getRememberMe();
    _authService.authStateChanges.listen((u) async {
      user = u;
      if (u != null) {
        await _prefs.setLastEmail(u.email ?? '');
      }
      notifyListeners();
    });
  }

  Future<void> setRemember(bool v) async {
    rememberMe = v;
    await _prefs.setRememberMe(v);
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    loading = true; error = null; notifyListeners();
    try {
      await _authService.login(email, password);
    } on FirebaseAuthException catch (e) {
      error = e.message;
    } finally {
      loading = false; notifyListeners();
    }
  }

  Future<void> register({required String email, required String password, required String displayName}) async {
    loading = true; error = null; notifyListeners();
    try {
      await _authService.register(email, password, displayName);
    } on FirebaseAuthException catch (e) {
      error = e.message;
    } finally {
      loading = false; notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
  }
}
