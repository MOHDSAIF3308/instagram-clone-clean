import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isLoading = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  AuthProvider() {
    checkAuth();
  }

  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('token')) {
      _isAuthenticated = true;
      notifyListeners();
    }
  }

  Future<void> login(String identifier, String password, Function(String) onError) async {
    _isLoading = true;
    notifyListeners();

    final res = await ApiService.login(identifier, password);

    _isLoading = false;
    if (res.containsKey('token')) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', res['token']);
      await prefs.setString('userId', res['user']['_id']);
      _isAuthenticated = true;
      notifyListeners();
    } else {
      onError(res['error']);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _isAuthenticated = false;
    notifyListeners();
  }
}