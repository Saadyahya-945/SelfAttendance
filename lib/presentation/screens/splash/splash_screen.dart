import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/data/providers/auth_provider.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    Future.delayed(const Duration(milliseconds: 2800), _navigate);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _navigate() {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    if (auth.isAuthenticated) {
      Navigator.pushReplacementNamed(context, AppConstants.homeRoute);
    } else {
      Navigator.pushReplacementNamed(context, AppConstants.userSetupRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -100, left: -100,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (_, __) => Container(
                width: 400, height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    AppColors.primaryGlow.withValues(alpha: 0.15 + _pulseController.value * 0.1),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80, right: -80,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (_, __) => Container(
                width: 300, height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    AppColors.primaryGlow.withValues(alpha: 0.1 + _pulseController.value * 0.08),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (_, child) => Container(
                          width: 100, height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3 + _pulseController.value * 0.2),
                                blurRadius: 30 + _pulseController.value * 20,
                                spreadRadius: 2 + _pulseController.value * 4,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.school_rounded,
                              color: AppColors.background, size: 52),
                        ),
                      )
                          .animate()
                          .scale(begin: const Offset(0.3, 0.3), duration: 600.ms, curve: Curves.elasticOut)
                          .fadeIn(duration: 400.ms),
                      const SizedBox(height: 28),
                      Text(AppConstants.appName,
                          style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary, letterSpacing: 1.0))
                          .animate(delay: 300.ms)
                          .fadeIn(duration: 500.ms)
                          .slideY(begin: 0.3, curve: Curves.easeOut),
                      const SizedBox(height: 8),
                      Text('Track your attendance effortlessly',
                          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary))
                          .animate(delay: 500.ms)
                          .fadeIn(duration: 500.ms),
                      const SizedBox(height: 60),
                      SizedBox(
                        width: 160,
                        child: LinearProgressIndicator(
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          borderRadius: BorderRadius.circular(4),
                          minHeight: 3,
                        ),
                      ).animate(delay: 700.ms).fadeIn(duration: 400.ms),
                    ],
                  ),
                ),
              ),
              const AppFooter(),
            ],
          ),
        ],
      ),
    );
  }
}
