import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/data/providers/auth_provider.dart';
import 'package:self_attendance/data/providers/settings_provider.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';
import 'package:self_attendance/presentation/widgets/neumorphic_card.dart';
import 'package:self_attendance/presentation/widgets/glow_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _buildProfileCard(auth).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Appearance'),
          NeumorphicCard(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _SettingsTile(
              icon: Icons.dark_mode_rounded, title: 'Dark Mode',
              subtitle: 'Premium dark theme (recommended)',
              trailing: Switch(value: settings.darkMode, onChanged: (v) => settings.setDarkMode(v)),
            ),
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Attendance'),
          NeumorphicCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Target Attendance',
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(10)),
                      child: Text('${settings.targetAttendance}%',
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ),
                  ],
                ),
                Slider(value: settings.targetAttendancePct, min: 40, max: 100, divisions: 12,
                    activeColor: AppColors.primary, inactiveColor: AppColors.border,
                    label: '${settings.targetAttendance}%',
                    onChanged: (v) => settings.setTargetAttendance(v.toInt())),
                Wrap(
                  spacing: 8,
                  children: AppConstants.attendanceTargetPresets.map((pct) {
                    final isSelected = settings.targetAttendance == pct;
                    return GestureDetector(
                      onTap: () => settings.setTargetAttendance(pct),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primarySoft : AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                        ),
                        child: Text('$pct%', style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? AppColors.primary : AppColors.textMuted,
                        )),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ).animate(delay: 150.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Notifications'),
          NeumorphicCard(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(children: [
              _SettingsTile(
                icon: Icons.notifications_rounded, title: 'Daily Reminder',
                subtitle: 'Remind me to mark attendance',
                trailing: Switch(value: settings.notificationsEnabled,
                    onChanged: (v) => settings.toggleNotifications(v)),
              ),
              if (settings.notificationsEnabled) ...[
                const Divider(color: AppColors.border, height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.access_time_rounded, title: 'Reminder Time',
                  subtitle: _formatTime(settings.notificationHour, settings.notificationMinute),
                  onTap: () => _pickTime(context, settings),
                ),
              ],
            ]),
          ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 16),
          _SectionHeader(title: 'About'),
          NeumorphicCard(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(children: [
              const _SettingsTile(icon: Icons.info_outline_rounded, title: 'App Version', subtitle: '1.0.0'),
              const Divider(color: AppColors.border, height: 1, indent: 56),
              const _SettingsTile(icon: Icons.person_rounded, title: 'Developer', subtitle: 'Yahya Kidwai'),
            ]),
          ).animate(delay: 250.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 24),
          GlowButton(label: 'Sign Out', outlined: true, width: double.infinity,
              icon: Icons.logout_rounded, textColor: AppColors.absent,
              onPressed: () => _confirmSignOut(context, auth))
              .animate(delay: 300.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 8),
          const AppFooter(),
        ],
      ),
    );
  }

  Widget _buildProfileCard(AuthProvider auth) {
    return NeumorphicCard(
      glowing: true, padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                border: Border.all(color: AppColors.primary, width: 2)),
            child: auth.userPhotoUrl != null
                ? ClipOval(child: Image.network(auth.userPhotoUrl!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _fallbackAvatar(auth.userName)))
                : _fallbackAvatar(auth.userName),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(auth.userName,
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                Text(auth.userEmail,
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackAvatar(String name) {
    return Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'S',
        style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.background)));
  }

  String _formatTime(int hour, int minute) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final period = hour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  Future<void> _pickTime(BuildContext context, SettingsProvider settings) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: settings.notificationHour, minute: settings.notificationMinute),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(colorScheme: const ColorScheme.dark(
            primary: AppColors.primary, surface: AppColors.card)),
        child: child!,
      ),
    );
    if (picked != null) settings.setNotificationTime(picked.hour, picked.minute);
  }

  void _confirmSignOut(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Sign Out?', style: GoogleFonts.poppins()),
        content: Text('Are you sure you want to sign out?', style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await auth.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, AppConstants.signInRoute, (_) => false);
              }
            },
            child: const Text('Sign Out', style: TextStyle(color: AppColors.absent)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Text(title.toUpperCase(),
          style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600,
              color: AppColors.primary, letterSpacing: 1.2)),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _SettingsTile({required this.icon, required this.title, required this.subtitle,
      this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppColors.primary, size: 18),
      ),
      title: Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
      subtitle: Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted) : null),
    );
  }
}
