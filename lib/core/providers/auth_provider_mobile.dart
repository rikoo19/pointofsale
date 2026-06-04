import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import '../services/database_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  
  final FirebaseAuthService _firebaseAuth = FirebaseAuthService();
  final FirestoreService _firestore = FirestoreService();

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  Future<void> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _firebaseAuth.login(
        email: email,
        password: password,
      );

      if (!result['success']) {
        throw Exception(result['error'] ?? 'Login gagal');
      }

      final userData = result['user'] as Map<String, dynamic>;
      
      _currentUser = User(
        id: userData['id'],
        name: userData['name'],
        email: userData['email'],
        role: userData['role'],
        isActive: true,
        createdAt: DateTime.now(),
      );

      await DatabaseService.instance.switchToUser(_currentUser!.id);
      await DatabaseService.instance.initDatabase(userId: _currentUser!.id);
      
      final db = await DatabaseService.instance.database;
      await db.insert(
        'users',
        {
          'id': _currentUser!.id,
          'name': _currentUser!.name,
          'email': _currentUser!.email,
          'password': '',
          'role': _currentUser!.role,
          'created_at': _currentUser!.createdAt.toIso8601String(),
          'last_login': DateTime.now().toIso8601String(),
          'is_active': 1,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', _currentUser!.id);
      await prefs.setBool('is_logged_in', true);

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      await _firebaseAuth.logout();
      _currentUser = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.setBool('is_logged_in', false);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> checkAuthStatus() async {
    _setLoading(true);
    try {
      if (_firebaseAuth.isLoggedIn) {
        final userId = _firebaseAuth.currentUserId;
        if (userId != null) {
          final userData = await _firebaseAuth.getUserData(userId);
          if (userData != null) {
            _currentUser = User(
              id: userId,
              name: userData['name'] ?? '',
              email: userData['email'] ?? '',
              role: userData['role'] ?? 'kasir',
              isActive: true,
              createdAt: DateTime.now(),
            );
            await DatabaseService.instance.switchToUser(userId);
            await DatabaseService.instance.initDatabase(userId: userId);
            final db = await DatabaseService.instance.database;
            await db.insert(
              'users',
              {
                'id': userId,
                'name': _currentUser!.name,
                'email': _currentUser!.email,
                'password': '',
                'role': _currentUser!.role,
                'created_at': _currentUser!.createdAt.toIso8601String(),
                'is_active': 1,
              },
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('user_id', userId);
            await prefs.setBool('is_logged_in', true);
          }
        }
      } else {
        final prefs = await SharedPreferences.getInstance();
        final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
        final userId = prefs.getString('user_id');
        if (isLoggedIn && userId != null) {
          await DatabaseService.instance.switchToUser(userId);
          final db = await DatabaseService.instance.database;
          final result = await db.query(
            'users',
            where: 'id = ? AND is_active = 1',
            whereArgs: [userId],
          );
          if (result.isNotEmpty) {
            _currentUser = User.fromJson(result.first);
          }
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(String name, String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _firebaseAuth.register(
        email: email,
        password: password,
        name: name,
        role: 'admin',
      );

      if (!result['success']) {
        throw Exception(result['error'] ?? 'Registrasi gagal');
      }

      final userData = result['user'] as Map<String, dynamic>;
      
      _currentUser = User(
        id: userData['id'],
        name: userData['name'],
        email: userData['email'],
        role: userData['role'],
        isActive: true,
        createdAt: DateTime.now(),
      );

      await DatabaseService.instance.switchToUser(_currentUser!.id);
      await DatabaseService.instance.initDatabase(userId: _currentUser!.id);

      final db = await DatabaseService.instance.database;
      await db.insert(
        'users',
        {
          'id': _currentUser!.id,
          'name': _currentUser!.name,
          'email': _currentUser!.email,
          'password': '',
          'role': _currentUser!.role,
          'created_at': _currentUser!.createdAt.toIso8601String(),
          'is_active': 1,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', _currentUser!.id);
      await prefs.setBool('is_logged_in', true);

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
