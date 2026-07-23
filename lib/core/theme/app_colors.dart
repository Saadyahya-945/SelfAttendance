import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Backgrounds
  static const Color background = Color(0xFF05070B);
  static const Color surface = Color(0xFF0D1117);
  static const Color card = Color(0xFF111827);
  static const Color cardElevated = Color(0xFF161F2E);

  // Primary Accent — Cyan Blue
  static const Color primary = Color(0xFF73C6FF);
  static const Color primaryDark = Color(0xFF4FACFE);
  static const Color primaryGlow = Color(0x3373C6FF);
  static const Color primarySoft = Color(0x1A73C6FF);

  // Status Colors
  static const Color present = Color(0xFF73C6FF);
  static const Color absent = Color(0xFFFF6B6B);
  static const Color cancelled = Color(0xFF4B5563);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);

  // Text
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF4B5563);
  static const Color textHint = Color(0xFF374151);

  // Borders & Shadows
  static const Color border = Color(0xFF1E2A3A);
  static const Color borderGlow = Color(0x5573C6FF);
  static const Color shadowDark = Color(0xFF020408);
  static const Color shadowLight = Color(0xFF101823);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF73C6FF), Color(0xFF4FACFE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF05070B), Color(0xFF0A0F18)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF111827), Color(0xFF0D1117)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Attendance percentage color thresholds
  static Color attendanceColor(double percentage) {
    if (percentage >= 75) return success;
    if (percentage >= 60) return warning;
    return absent;
  }
}
