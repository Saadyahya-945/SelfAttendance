import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/constants/app_constants.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Center(
        child: Text(
          AppConstants.footerText,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.textMuted,
            letterSpacing: 0.3,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
