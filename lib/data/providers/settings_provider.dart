import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:self_attendance/core/constants/app_constants.dart';

class SettingsProvider extends ChangeNotifier {
  bool _darkMode = true;
  int _targetAttendance = AppConstants.defaultAttendanceTarget;
  int _cacheLimit = AppConstants.defaultCacheLimit;
  bool _isLoaded = false;

  bool get darkMode => _darkMode;
  int get targetAttendance => _targetAttendance;
  double get targetAttendancePct => _targetAttendance.toDouble();
  int get cacheLimit => _cacheLimit;
  String get cacheLimitStr => _cacheLimit == 0 ? 'Unlimited' : '$_cacheLimit MB';
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _darkMode = prefs.getBool(AppConstants.prefDarkMode) ?? true;
    _targetAttendance = prefs.getInt(AppConstants.prefTargetAttendance) ??
        AppConstants.defaultAttendanceTarget;
    _cacheLimit = prefs.getInt(AppConstants.prefCacheLimit) ??
        AppConstants.defaultCacheLimit;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefDarkMode, value);
    notifyListeners();
  }

  Future<void> setTargetAttendance(int value) async {
    _targetAttendance = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefTargetAttendance, value);
    notifyListeners();
  }

  Future<void> setCacheLimit(int mb) async {
    _cacheLimit = mb;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefCacheLimit, mb);
    notifyListeners();
  }
}
