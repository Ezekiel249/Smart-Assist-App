import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class AuthStore extends ChangeNotifier {
  static const String _authUserIdKey = 'auth_user_id';

  String? _userId;
  bool _isInitialized = false;

  bool get isAuthenticated => _userId != null;
  String? get userId => _userId;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    if (_isInitialized) return;
    
    _userId = StorageService.getString(_authUserIdKey);
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    // 3 Mock Users for Database/Backend simulation
    final mockUsers = {
      'admin@example.com': '1',
      'user@example.com': '2',
      'guest@example.com': '3',
    };

    if (password == 'password123' && mockUsers.containsKey(email)) {
      _userId = mockUsers[email];
      await StorageService.setString(_authUserIdKey, _userId!);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _userId = null;
    await StorageService.remove(_authUserIdKey);
    notifyListeners();
  }
}
