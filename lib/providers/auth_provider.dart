import 'package:flutter/material.dart';

import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  Map<String, dynamic>? user;
  bool isLoading = true;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    final me = await ApiService.fetchMe();
    user = me;
    isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    final success = await ApiService.login(email, password);
    if (success) {
      user = await ApiService.fetchMe();
      notifyListeners();
    }
    return success;
  }

  Future<void> logout() async {
    await ApiService.logout();
    user = null;
    notifyListeners();
  }

  bool get isAuthenticated => user != null;
  String get role => user?['rol'] ?? '';
  String get nombre => user?['nombre'] ?? '';
}
