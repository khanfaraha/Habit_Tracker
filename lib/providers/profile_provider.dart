import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';

class ProfileProvider extends ChangeNotifier {
  final _fs = FirestoreService();
  UserProfile? profile;
  String? _uid;
  bool saving = false;

  void bind(AuthProvider auth) {
    final uid = auth.user?.uid;
    if (_uid == uid) return;
    _uid = uid;
    if (uid != null) {
      _fs.userStream(uid).listen((doc) {
        final data = doc.data();
        if (data != null) {
          profile = UserProfile.fromMap(data);
          notifyListeners();
        }
      });
    } else {
      profile = null;
      notifyListeners();
    }
  }

  Future<void> createOrUpdate(UserProfile p) async {
    if (_uid == null) return;
    saving = true; notifyListeners();
    await _fs.setUser(_uid!, p.toMap());
    saving = false; notifyListeners();
  }
}
