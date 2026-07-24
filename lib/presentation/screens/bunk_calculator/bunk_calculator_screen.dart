import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/utils/attendance_utils.dart';
import 'package:self_attendance/data/providers/subject_provider.dart';
import 'package:self_attendance/data/providers/settings_provider.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';
import 'package:self_attendance/presentation/widgets/neumorphic_card.dart';

class BunkCalculatorScreen extends StatefulWidget {
  const BunkCalculatorScreen({super.key});
  @override
  State<BunkCalculatorScreen> createState() => _BunkCalculatorScreenState();
}

class _BunkCalculatorScreenState extends State<BunkCalculatorScreen> {
  double _target = 75;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SettingsProvider>();
      setState(() => _target = settings.targetAttendancePct);
    });
  }

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<SubjectProvider>().allStats;
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(title: const Text('Bunk Calculator')),
      body: Column(
        children: [
          _buildTargetSelector(),
          Expanded(
            child: stats.isEmpty
                ? _buildEmptyState()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      ...stats.asMap().entries.map((e) => _buildBunkCard(e.value, e.key)),
                      const AppFooter(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetSelector() {
    return NeumorphicCard(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Target Attendance',
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderGlow)),
                child: Text('${_target.toInt()}%',
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700,
                        color: AppColors.primary)),
              ),
            ],
          ),
          Slider(value: _target, min: 40, max: 100, divisions: 12,
              activeColor: AppColors.primary, inactiveColor: AppColors.border,
              label: '${_target.toInt()}%',
              onChanged: (v) => setState(() => _target = v)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [45, 60, 75, 80, 85, 90].map((pct) {
              final isSelected = _target == pct.toDouble();
              return GestureDetector(
                onTap: () => setState(() => _target = pct.toDouble()),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primarySoft : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                  ),
                  child: Text('$pct%', style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? AppColors.primary : AppColors.textMuted,
                  )),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 4),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildBunkCard(dynamic stats, int index) {
    final canBunk = AttendanceUtils.canBunkClasses(
        present: stats.presentCount as int, absent: stats.absentCount as int, targetPct: _target);
    final pct = stats.attendancePercentage as double;
    final isSafe = canBunk != null && canBunk > 0;
    final color = isSafe ? AppColors.success : pct >= _target ? AppColors.warning : AppColors.absent;
    final message = AttendanceUtils.getBunkMessage(
        present: stats.presentCount as int, absent: stats.absentCount as int, targetPct: _target);
    final needed = AttendanceUtils.classesNeededToReachTarget(
        present: stats.presentCount as int, absent: stats.absentCount as int, targetPct: _target);

    return NeumorphicCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      glowing: isSafe,
      glowColor: color.withValues(alpha: 0.3),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Center(
              child: Text(
                (stats.subject.name as String).isNotEmpty ? (stats.subject.name as String)[0].toUpperCase() : '?',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: color),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stats.subject.name as String,
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(message,
                    style: GoogleFonts.poppins(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${pct.toStringAsFixed(1)}%',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700,
                      color: AppColors.attendanceColor(pct))),
              Text('current', style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted)),
              if (canBunk != null && canBunk > 0)
                Text('Bunk: $canBunk',
                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600,
                        color: AppColors.success))
              else if (needed > 0)
                Text('Need: $needed',
                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600,
                        color: AppColors.absent)),
            ],
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: 80 * index))
        .fadeIn(duration: 350.ms)
        .slideY(begin: 0.1);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calculate_rounded, color: AppColors.textMuted, size: 60),
          const SizedBox(height: 16),
          Text('No subjects added yet', style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text('Add subjects from the Home tab', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
