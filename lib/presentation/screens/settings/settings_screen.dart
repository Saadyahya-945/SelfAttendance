import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/data/providers/auth_provider.dart';
import 'package:self_attendance/data/providers/settings_provider.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';
import 'package:self_attendance/presentation/widgets/neumorphic_card.dart';
import 'package:self_attendance/presentation/widgets/glow_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _buildProfileCard(context, auth).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 16),

          const _SectionHeader(title: 'Appearance'),
          NeumorphicCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(10)),
                      child: Icon(
                        settings.darkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: AppColors.primary, size: 18,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Light Theme',
                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                        Text(settings.darkMode ? 'Disabled (Dark Mode Active)' : 'Enabled (Light Mode Active)',
                            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                Switch(
                  value: !settings.darkMode,
                  onChanged: (isLight) => settings.setDarkMode(!isLight),
                  activeThumbColor: AppColors.primary,
                ),
              ],
            ),
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 16),

          const _SectionHeader(title: 'Attendance'),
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

          const _SectionHeader(title: 'Data & Storage'),
          NeumorphicCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Offline Cache Limit',
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(10)),
                      child: Text(settings.cacheLimitStr,
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Limit offline storage size allocated for local history & reports',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.cacheLimitPresets.map((mb) {
                    final isSelected = settings.cacheLimit == mb;
                    final label = mb == 0 ? 'Unlimited' : '$mb MB';
                    return GestureDetector(
                      onTap: () => settings.setCacheLimit(mb),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primarySoft : AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                        ),
                        child: Text(label, style: GoogleFonts.poppins(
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
          ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 16),

          const _SectionHeader(title: 'Developer Profile'),
          NeumorphicCard(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(children: [
              const _SettingsTile(
                icon: Icons.person_rounded,
                title: 'Developer',
                subtitle: 'Yahya Kidwai',
              ),
              const Divider(color: AppColors.border, height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.link_rounded,
                title: 'LinkedIn',
                subtitle: 'linkedin.com/in/yahya-kidwai-811b68394',
                onTap: () => _launchUrl('https://www.linkedin.com/in/yahya-kidwai-811b68394/'),
              ),
              const Divider(color: AppColors.border, height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.code_rounded,
                title: 'GitHub',
                subtitle: 'github.com/Saadyahya-945',
                onTap: () => _launchUrl('https://github.com/Saadyahya-945'),
              ),
              const Divider(color: AppColors.border, height: 1, indent: 56),
              const _SettingsTile(
                icon: Icons.offline_pin_rounded,
                title: 'Mode',
                subtitle: '100% Offline Device Storage',
              ),
              const Divider(color: AppColors.border, height: 1, indent: 56),
              const _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: 'App Version',
                subtitle: '1.0.0',
              ),
            ]),
          ).animate(delay: 250.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 24),
          GlowButton(
            label: 'Edit Profile Name',
            outlined: true,
            width: double.infinity,
            icon: Icons.edit_rounded,
            onPressed: () => _showEditProfileDialog(context, auth),
          ).animate(delay: 300.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 8),
          const AppFooter(),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, AuthProvider auth) {
    return NeumorphicCard(
      glowing: true, padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                border: Border.all(color: AppColors.primary, width: 2)),
            child: _fallbackAvatar(auth.userName),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(auth.userName.isNotEmpty ? auth.userName : 'Student',
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                Text('Offline User Profile',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: AppColors.primary, size: 20),
            onPressed: () => _showEditProfileDialog(context, auth),
          ),
        ],
      ),
    );
  }

  Widget _fallbackAvatar(String name) {
    return Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'S',
        style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.background)));
  }

  void _showEditProfileDialog(BuildContext context, AuthProvider auth) {
    final firstNameCtrl = TextEditingController(text: auth.firstName);
    final lastNameCtrl = TextEditingController(text: auth.lastName);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Edit Profile', style: GoogleFonts.poppins(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: firstNameCtrl,
                style: GoogleFonts.poppins(color: AppColors.textPrimary, fontSize: 14),
                decoration: const InputDecoration(labelText: 'First Name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: lastNameCtrl,
                style: GoogleFonts.poppins(color: AppColors.textPrimary, fontSize: 14),
                decoration: const InputDecoration(labelText: 'Last Name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await auth.saveProfile(firstNameCtrl.text.trim(), lastNameCtrl.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: Text('Save', style: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.w600)),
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
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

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
      trailing: onTap != null
          ? const Icon(Icons.open_in_new_rounded, color: AppColors.primary, size: 18)
          : null,
    );
  }
}
