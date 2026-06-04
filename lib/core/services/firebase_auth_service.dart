import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseAuthService {
  static final FirebaseAuthService _instance = FirebaseAuthService._internal();
  factory FirebaseAuthService() => _instance;
  FirebaseAuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Register new user with email and password
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    String role = 'kasir',
  }) async {
    String? userId;
    
    try {
      // Create user in Firebase Auth
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      // Check if it's the known type cast bug but user is actually created
      if (e.toString().contains('PigeonUserDetails') && _auth.currentUser != null) {
        print('⚠️ Firebase plugin bug occurred but user is registered');
        userId = _auth.currentUser!.uid;
      } else if (e is FirebaseAuthException) {
        // Re-throw FirebaseAuthException for proper handling
        rethrow;
      } else {
        throw Exception('Registration failed: $e');
      }
    }

    try {
      // Small delay to ensure auth state is ready
      await Future.delayed(const Duration(milliseconds: 200));

      // Get current user ID
      userId ??= _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('Failed to create user');
      }

      // Create user document in Firestore
      await _firestore.collection('users').doc(userId).set({
        'id': userId,
        'name': name,
        'email': email,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('🔥 Firebase: User registered successfully');

      return {
        'success': true,
        'userId': userId,
        'user': {
          'id': userId,
          'name': name,
          'email': email,
          'role': role,
        },
      };
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      
      String errorMessage;
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'Email sudah terdaftar';
          break;
        case 'invalid-email':
          errorMessage = 'Format email tidak valid';
          break;
        case 'weak-password':
          errorMessage = 'Password terlalu lemah (minimal 6 karakter)';
          break;
        default:
          errorMessage = 'Registrasi gagal: ${e.message}';
      }

      return {
        'success': false,
        'error': errorMessage,
      };
    } catch (e) {
      print('❌ Registration error: $e');
      return {
        'success': false,
        'error': 'Terjadi kesalahan saat registrasi',
      };
    }
  }

  /// Login with email and password
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    String? userId;
    
    try {
      // Sign in with Firebase Auth
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      // Check if it's the known type cast bug but user is actually logged in
      if (e.toString().contains('PigeonUserDetails') && _auth.currentUser != null) {
        print('⚠️ Firebase plugin bug occurred but user is logged in');
        userId = _auth.currentUser!.uid;
      } else if (e is FirebaseAuthException) {
        // Re-throw FirebaseAuthException for proper handling
        rethrow;
      } else {
        throw Exception('Login failed: $e');
      }
    }

    try {
      // Small delay to ensure auth state is ready
      await Future.delayed(const Duration(milliseconds: 200));

      // Get current user ID
      userId ??= _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('Login failed - no user ID');
      }

      // Get user data from Firestore
      final userDoc = await _firestore.collection('users').doc(userId).get();
      
      // If user document doesn't exist, create it (fallback for incomplete registration)
      if (!userDoc.exists) {
        print('⚠️ User document not found in Firestore, creating...');
        
        // Extract name from email (before @)
        final String defaultName = email.split('@')[0];
        
        await _firestore.collection('users').doc(userId).set({
          'id': userId,
          'name': defaultName,
          'email': email,
          'role': 'kasir',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        print('✅ User document created successfully');
        
        // Return newly created user data
        return {
          'success': true,
          'userId': userId,
          'user': {
            'id': userId,
            'name': defaultName,
            'email': email,
            'role': 'kasir',
          },
        };
      }

      final userData = userDoc.data()!;

      print('🔥 Firebase: User logged in successfully');

      // Return user data
      return {
        'success': true,
        'userId': userId,
        'user': {
          'id': userId,
          'name': userData['name'] ?? '',
          'email': userData['email'] ?? email,
          'role': userData['role'] ?? 'kasir',
        },
      };
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'Email tidak terdaftar';
          break;
        case 'wrong-password':
          errorMessage = 'Password salah';
          break;
        case 'invalid-email':
          errorMessage = 'Format email tidak valid';
          break;
        case 'user-disabled':
          errorMessage = 'Akun telah dinonaktifkan';
          break;
        default:
          errorMessage = 'Login gagal: ${e.message}';
      }

      return {
        'success': false,
        'error': errorMessage,
      };
    } catch (e) {
      print('❌ Login error: $e');
      return {
        'success': false,
        'error': 'Terjadi kesalahan saat login',
      };
    }
  }

  /// Logout current user
  Future<void> logout() async {
    try {
      await _auth.signOut();
      print('🔥 Firebase: User logged out successfully');
    } catch (e) {
      print('❌ Logout error: $e');
      rethrow;
    }
  }

  /// Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      
      if (!userDoc.exists) {
        return null;
      }

      return userDoc.data();
    } catch (e) {
      print('❌ Get user data error: $e');
      return null;
    }
  }

  /// Update user data in Firestore
  Future<bool> updateUserData(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('🔥 Firebase: User data updated successfully');
      return true;
    } catch (e) {
      print('❌ Update user data error: $e');
      return false;
    }
  }

  /// Reset password
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      
      return {
        'success': true,
        'message': 'Link reset password telah dikirim ke email Anda',
      };
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'Email tidak terdaftar';
          break;
        case 'invalid-email':
          errorMessage = 'Format email tidak valid';
          break;
        default:
          errorMessage = 'Gagal mengirim link reset password';
      }

      return {
        'success': false,
        'error': errorMessage,
      };
    } catch (e) {
      print('❌ Reset password error: $e');
      return {
        'success': false,
        'error': 'Terjadi kesalahan saat reset password',
      };
    }
  }
}
