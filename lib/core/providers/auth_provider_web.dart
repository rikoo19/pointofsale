import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await ApiAuthService().login(email: email, password: password);
      if (!(res['success'] as bool)) throw Exception(res['error'] ?? 'Login gagal');
      final user = Map<String, dynamic>.from(res['user']);
      _currentUser = User(
        id: user['id'],
        name: user['name'],
        email: user['email'],
        role: user['role'] ?? 'kasir',
        isActive: true,
        createdAt: DateTime.now(),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', _currentUser!.id);
      await prefs.setString('auth_token', res['token'] as String);
      await prefs.setBool('is_logged_in', true);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await ApiAuthService().register(name: name, email: email, password: password);
      if (!(res['success'] as bool)) throw Exception(res['error'] ?? 'Registrasi gagal');
      final user = Map<String, dynamic>.from(res['user']);
      _currentUser = User(
        id: user['id'],
        name: user['name'],
        email: user['email'],
        role: user['role'] ?? 'admin',
        isActive: true,
        createdAt: DateTime.now(),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', _currentUser!.id);
      await prefs.setString('auth_token', res['token'] as String);
      await prefs.setBool('is_logged_in', true);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.setBool('is_logged_in', false);
    _currentUser = null;
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      final userId = prefs.getString('user_id');
      if (isLoggedIn && userId != null) {
        _currentUser = User(
          id: userId,
          name: '',
          email: '',
          role: 'kasir',
          isActive: true,
          createdAt: DateTime.now(),
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
