import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/data/providers/auth_provider.dart';
import 'package:self_attendance/presentation/widgets/glow_button.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    await auth.signInWithGoogle();
    if (mounted && auth.isAuthenticated) {
      Navigator.pushReplacementNamed(context, AppConstants.homeRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 60, right: -60,
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (_, __) => Opacity(
                opacity: 0.12 + _bgController.value * 0.06,
                child: Container(
                  width: 280, height: 280,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [AppColors.primary, Colors.transparent]),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 120, left: -80,
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (_, __) => Opacity(
                opacity: 0.08 + _bgController.value * 0.05,
                child: Container(
                  width: 240, height: 240,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [AppColors.primaryDark, Colors.transparent]),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 90, height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryGradient,
                            boxShadow: [
                              BoxShadow(color: AppColors.primary.withValues(alpha: 0.4),
                                  blurRadius: 30, spreadRadius: 4),
                            ],
                          ),
                          child: const Icon(Icons.school_rounded,
                              color: AppColors.background, size: 46),
                        )
                            .animate()
                            .scale(begin: const Offset(0.5, 0.5), duration: 600.ms, curve: Curves.elasticOut)
                            .fadeIn(duration: 400.ms),
                        const SizedBox(height: 32),
                        Text(AppConstants.appName,
                            style: GoogleFonts.poppins(fontSize: 30, fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary, letterSpacing: 0.8))
                            .animate(delay: 200.ms)
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: 0.2),
                        const SizedBox(height: 48),
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: AppColors.border, width: 1),
                            boxShadow: const [
                              BoxShadow(color: AppColors.shadowDark, blurRadius: 20, offset: Offset(4, 4)),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text('Welcome Back! 👋',
                                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary)),
                              const SizedBox(height: 8),
                              Text('Sign in to track your attendance\nand never miss a class again.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
                              const SizedBox(height: 32),
                              Consumer<AuthProvider>(
                                builder: (context, auth, _) {
                                  return GlowButton(
                                    label: 'Continue with Google',
                                    width: double.infinity,
                                    isLoading: auth.isSigningIn,
                                    leadingWidget: const Icon(Icons.g_mobiledata,
                                        size: 24, color: AppColors.background),
                                    onPressed: auth.isSigningIn ? null : () => _handleSignIn(context),
                                  );
                                },
                              ),
                              if (context.watch<AuthProvider>().error != null) ...[
                                const SizedBox(height: 16),
                                Text(context.watch<AuthProvider>().error!,
                                    style: GoogleFonts.poppins(color: AppColors.absent, fontSize: 12),
                                    textAlign: TextAlign.center),
                              ],
                            ],
                          ),
                        ).animate(delay: 400.ms).fadeIn(duration: 600.ms).slideY(begin: 0.3, curve: Curves.easeOut),
                      ],
                    ),
                  ),
                ),
                const AppFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
