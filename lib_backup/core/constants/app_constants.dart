class AppConstants {
  AppConstants._();

  static const String appName = 'Self Attendance';
  static const String footerText = '© Designed and Developed by Yahya Kidwai';
  static const String packageName = 'com.yahyakidwai.selfattendance';

  // Default Settings
  static const int defaultAttendanceTarget = 75;
  static const List<int> attendanceTargetPresets = [45, 60, 75, 80, 85, 90];

  // Routes
  static const String splashRoute = '/';
  static const String signInRoute = '/signin';
  static const String homeRoute = '/home';
  static const String subjectDetailRoute = '/subject';
  static const String timetableRoute = '/timetable';
  static const String bunkCalculatorRoute = '/bunk';
  static const String reportsRoute = '/reports';
  static const String settingsRoute = '/settings';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String subjectsCollection = 'subjects';
  static const String attendanceCollection = 'attendance';
  static const String timetableCollection = 'timetable';

  // SharedPreferences Keys
  static const String prefTargetAttendance = 'target_attendance';
  static const String prefDarkMode = 'dark_mode';
  static const String prefNotificationsEnabled = 'notifications_enabled';
  static const String prefNotificationHour = 'notification_hour';
  static const String prefNotificationMinute = 'notification_minute';
  static const String prefUserId = 'user_id';
  static const String prefUserName = 'user_name';
  static const String prefUserEmail = 'user_email';
  static const String prefUserPhoto = 'user_photo';

  // Days of week
  static const List<String> daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  // Attendance Status
  static const String statusPresent = 'present';
  static const String statusAbsent = 'absent';
  static const String statusCancelled = 'cancelled';

  // Notification
  static const int notificationId = 1001;
  static const String notificationChannelId = 'self_attendance_channel';
  static const String notificationChannelName = 'Self Attendance Reminders';
  static const String notificationChannelDesc = 'Daily attendance reminder notifications';
}
