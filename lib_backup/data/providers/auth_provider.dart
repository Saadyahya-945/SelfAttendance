import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:self_attendance/data/services/auth_service.dart';
import 'package:self_attendance/data/services/firestore_service.dart';

enum AuthState { loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  AuthState _state = AuthState.loading;
  User? _user;
  String? _error;
  bool _isSigningIn = false;

  AuthState get state => _state;
  User? get user => _user;
  String? get error => _error;
  bool get isSigningIn => _isSigningIn;
  bool get isAuthenticated => _state == AuthState.authenticated;

  AuthProvider() {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((user) {
      _user = user;
      _state = user != null ? AuthState.authenticated : AuthState.unauthenticated;
      notifyListeners();
    });
  }

  Future<void> signInWithGoogle() async {
    _isSigningIn = true;
    _error = null;
    notifyListeners();
    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        await _firestoreService.saveUserProfile(user.uid, {
          'name': user.displayName,
          'email': user.email,
          'photoUrl': user.photoURL,
          'lastLogin': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      _error = 'Sign-in failed. Please try again.';
    } finally {
      _isSigningIn = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  String get userName => _user?.displayName ?? 'Student';
  String get userEmail => _user?.email ?? '';
  String? get userPhotoUrl => _user?.photoURL;
  String get userId => _user?.uid ?? '';
}
