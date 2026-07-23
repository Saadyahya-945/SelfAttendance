import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/data/providers/auth_provider.dart';
import 'package:self_attendance/presentation/widgets/glow_button.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';

class UserSetupScreen extends StatefulWidget {
  const UserSetupScreen({super.key});

  @override
  State<UserSetupScreen> createState() => _UserSetupScreenState();
}

class _UserSetupScreenState extends State<UserSetupScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();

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
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);

    final success = await auth.saveProfile(
      _firstNameCtrl.text.trim(),
      _lastNameCtrl.text.trim(),
    );

    if (mounted && success) {
      navigator.pushReplacementNamed(AppConstants.homeRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background ambient glows
          Positioned(
            top: 60,
            right: -60,
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (_, __) => Opacity(
                opacity: 0.12 + _bgController.value * 0.06,
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                        colors: [AppColors.primary, Colors.transparent]),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -80,
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (_, __) => Opacity(
                opacity: 0.08 + _bgController.value * 0.05,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                        colors: [AppColors.primaryDark, Colors.transparent]),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 24),
                        // Logo Icon
                        Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.4),
                                blurRadius: 30,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.school_rounded,
                              color: AppColors.background, size: 44),
                        )
                            .animate()
                            .scale(
                                begin: const Offset(0.5, 0.5),
                                duration: 600.ms,
                                curve: Curves.elasticOut)
                            .fadeIn(duration: 400.ms),
                        const SizedBox(height: 24),
                        Text(AppConstants.appName,
                            style: GoogleFonts.poppins(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: 0.8))
                            .animate(delay: 200.ms)
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: 0.2),
                        const SizedBox(height: 36),
                        // Setup Form Card
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: AppColors.border, width: 1),
                            boxShadow: const [
                              BoxShadow(
                                  color: AppColors.shadowDark,
                                  blurRadius: 20,
                                  offset: Offset(4, 4)),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Welcome! 👋',
                                    style: GoogleFonts.poppins(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary)),
                                const SizedBox(height: 6),
                                Text(
                                    'Enter your First and Last Name to set up your offline attendance workspace.',
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                        height: 1.4)),
                                const SizedBox(height: 24),
                                // First Name Field
                                TextFormField(
                                  controller: _firstNameCtrl,
                                  textCapitalization: TextCapitalization.words,
                                  style: GoogleFonts.poppins(
                                      color: AppColors.textPrimary, fontSize: 14),
                                  decoration: InputDecoration(
                                    labelText: 'First Name',
                                    hintText: 'e.g. Alex',
                                    prefixIcon: const Icon(Icons.person_rounded,
                                        color: AppColors.textMuted, size: 20),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Please enter your first name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                // Last Name Field
                                TextFormField(
                                  controller: _lastNameCtrl,
                                  textCapitalization: TextCapitalization.words,
                                  style: GoogleFonts.poppins(
                                      color: AppColors.textPrimary, fontSize: 14),
                                  decoration: InputDecoration(
                                    labelText: 'Last Name',
                                    hintText: 'e.g. Morgan',
                                    prefixIcon: const Icon(Icons.badge_rounded,
                                        color: AppColors.textMuted, size: 20),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Please enter your last name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 28),
                                GlowButton(
                                  label: 'Get Started',
                                  width: double.infinity,
                                  isLoading: auth.isSaving,
                                  icon: Icons.arrow_forward_rounded,
                                  onPressed: auth.isSaving ? null : _handleSave,
                                ),
                                if (auth.error != null) ...[
                                  const SizedBox(height: 16),
                                  Center(
                                    child: Text(
                                      auth.error!,
                                      style: GoogleFonts.poppins(
                                          color: AppColors.absent, fontSize: 12),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                            .animate(delay: 400.ms)
                            .fadeIn(duration: 600.ms)
                            .slideY(begin: 0.3, curve: Curves.easeOut),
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
