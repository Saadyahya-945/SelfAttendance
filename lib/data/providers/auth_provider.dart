import 'package:flutter/material.dart';
import 'package:self_attendance/data/services/local_storage_service.dart';

enum AuthState { loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final LocalStorageService _storageService = LocalStorageService();

  AuthState _state = AuthState.loading;
  String _firstName = '';
  String _lastName = '';
  String _userId = '';
  String? _error;
  bool _isSaving = false;

  AuthState get state => _state;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String get userName => '$_firstName $_lastName'.trim();
  String get userEmail => 'Offline Student';
  String get userId => _userId;
  String? get error => _error;
  bool get isSaving => _isSaving;
  bool get isAuthenticated => _state == AuthState.authenticated && _firstName.isNotEmpty;

  AuthProvider() {
    init();
  }

  Future<void> init() async {
    _state = AuthState.loading;
    notifyListeners();

    final profile = await _storageService.getUserProfile();
    _firstName = profile['firstName'] ?? '';
    _lastName = profile['lastName'] ?? '';
    _userId = profile['userId'] ?? 'local_user';

    if (_firstName.isNotEmpty) {
      _state = AuthState.authenticated;
    } else {
      _state = AuthState.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> saveProfile(String firstName, String lastName) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      if (firstName.trim().isEmpty) {
        _error = 'First Name cannot be empty';
        _isSaving = false;
        notifyListeners();
        return false;
      }

      await _storageService.saveUserProfile(firstName, lastName);
      _firstName = firstName.trim();
      _lastName = lastName.trim();
      final profile = await _storageService.getUserProfile();
      _userId = profile['userId'] ?? 'local_user';
      _state = AuthState.authenticated;
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to save profile. Please try again.';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> clearProfile() async {
    await _storageService.clearUserProfile();
    _firstName = '';
    _lastName = '';
    _state = AuthState.unauthenticated;
    notifyListeners();
  }
}
