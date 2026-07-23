import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:self_attendance/data/services/notification_service.dart';
import 'package:self_attendance/core/constants/app_constants.dart';

class SettingsProvider extends ChangeNotifier {
  bool _darkMode = true;
  int _targetAttendance = AppConstants.defaultAttendanceTarget;
  bool _notificationsEnabled = false;
  int _notificationHour = 8;
  int _notificationMinute = 0;
  bool _isLoaded = false;

  bool get darkMode => _darkMode;
  int get targetAttendance => _targetAttendance;
  double get targetAttendancePct => _targetAttendance.toDouble();
  bool get notificationsEnabled => _notificationsEnabled;
  int get notificationHour => _notificationHour;
  int get notificationMinute => _notificationMinute;
  bool get isLoaded => _isLoaded;

  final NotificationService _notificationService = NotificationService();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _darkMode = prefs.getBool(AppConstants.prefDarkMode) ?? true;
    _targetAttendance = prefs.getInt(AppConstants.prefTargetAttendance) ??
        AppConstants.defaultAttendanceTarget;
    _notificationsEnabled =
        prefs.getBool(AppConstants.prefNotificationsEnabled) ?? false;
    _notificationHour = prefs.getInt(AppConstants.prefNotificationHour) ?? 8;
    _notificationMinute = prefs.getInt(AppConstants.prefNotificationMinute) ?? 0;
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

  Future<void> toggleNotifications(bool enabled) async {
    if (enabled) {
      await _notificationService.scheduleDailyReminder(
        hour: _notificationHour,
        minute: _notificationMinute,
      );
    } else {
      await _notificationService.cancelDailyReminder();
    }
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  Future<void> setNotificationTime(int hour, int minute) async {
    _notificationHour = hour;
    _notificationMinute = minute;
    if (_notificationsEnabled) {
      await _notificationService.scheduleDailyReminder(
          hour: hour, minute: minute);
    }
    notifyListeners();
  }
}
