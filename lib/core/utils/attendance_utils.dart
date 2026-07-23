import 'package:self_attendance/core/constants/app_constants.dart';

class AttendanceUtils {
  AttendanceUtils._();

  /// Attendance % = (present / (present + absent)) × 100
  /// Cancelled classes are completely excluded from calculation
  static double calculatePercentage({
    required int present,
    required int absent,
  }) {
    final total = present + absent;
    if (total == 0) return 0.0;
    return (present / total) * 100;
  }

  /// How many more classes can be missed while staying above [targetPct]
  static int? canBunkClasses({
    required int present,
    required int absent,
    required double targetPct,
  }) {
    int total = present + absent;
    final current = calculatePercentage(present: present, absent: absent);
    if (current < targetPct && total > 0) return null;

    int canBunk = 0;
    for (int extra = 1; extra <= 1000; extra++) {
      final newTotal = total + extra;
      final newPct = (present / newTotal) * 100;
      if (newPct < targetPct) break;
      canBunk = extra;
    }
    return canBunk;
  }

  /// How many consecutive classes must be attended to reach [targetPct]
  static int classesNeededToReachTarget({
    required int present,
    required int absent,
    required double targetPct,
  }) {
    final current = calculatePercentage(present: present, absent: absent);
    if (current >= targetPct) return 0;

    int extraPresent = 0;
    for (int extra = 1; extra <= 1000; extra++) {
      final newPresent = present + extra;
      final newTotal = present + absent + extra;
      final newPct = (newPresent / newTotal) * 100;
      if (newPct >= targetPct) {
        extraPresent = extra;
        break;
      }
    }
    return extraPresent;
  }

  static String getBunkMessage({
    required int present,
    required int absent,
    required double targetPct,
  }) {
    final canBunk = canBunkClasses(
      present: present,
      absent: absent,
      targetPct: targetPct,
    );

    if (canBunk == null || canBunk == 0) {
      final needed = classesNeededToReachTarget(
        present: present,
        absent: absent,
        targetPct: targetPct,
      );
      if (needed == 0) {
        return 'You need to attend at least 1 more class to reach ${targetPct.toInt()}%';
      }
      return 'Attend $needed more consecutive class${needed == 1 ? '' : 'es'} to reach ${targetPct.toInt()}%';
    }
    return 'You can safely bunk $canBunk more class${canBunk == 1 ? '' : 'es'} and stay above ${targetPct.toInt()}%';
  }

  static String formatPercentage(double pct) {
    return '${pct.toStringAsFixed(1)}%';
  }

  static String statusLabel(String status) {
    switch (status) {
      case AppConstants.statusPresent:
        return 'Present';
      case AppConstants.statusAbsent:
        return 'Absent';
      case AppConstants.statusCancelled:
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }
}
