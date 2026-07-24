import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/data/models/subject_model.dart';

class SubjectCard extends StatelessWidget {
  final SubjectStats stats;
  final VoidCallback? onTap;
  final int index;

  const SubjectCard({super.key, required this.stats, this.onTap, this.index = 0});

  @override
  Widget build(BuildContext context) {
    final pct = stats.attendancePercentage;
    final color = AppColors.attendanceColor(pct);
    final cardBg = AppColors.getCard(context);
    final cardBorder = AppColors.getBorder(context);
    final textPrimary = AppColors.getTextPrimary(context);
    final textSecondary = AppColors.getTextSecondary(context);
    final textMuted = AppColors.getTextMuted(context);
    final isDark = AppColors.isDark(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: cardBorder, width: 1),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 4)),
            BoxShadow(
              color: isDark ? AppColors.shadowDark : Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(3, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            splashColor: AppColors.primarySoft,
            highlightColor: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
                        ),
                        child: Center(
                          child: Text(
                            stats.subject.name.isNotEmpty ? stats.subject.name[0].toUpperCase() : '?',
                            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: color),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(stats.subject.name,
                                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600,
                                    color: textPrimary),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(6)),
                                  child: Text(stats.subject.code,
                                      style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500,
                                          color: AppColors.primary)),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(stats.subject.teacherName,
                                      style: GoogleFonts.poppins(fontSize: 11, color: textSecondary),
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
                        ),
                        child: Text('${pct.toStringAsFixed(1)}%',
                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AttendanceProgressBar(percentage: pct, color: color),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatChip(label: 'Present', value: '${stats.presentCount}', color: AppColors.present, labelColor: textMuted),
                      _StatChip(label: 'Absent', value: '${stats.absentCount}', color: AppColors.absent, labelColor: textMuted),
                      _StatChip(label: 'Cancelled', value: '${stats.cancelledCount}', color: AppColors.cancelled, labelColor: textMuted),
                      _StatChip(label: 'Total', value: '${stats.totalConducted}', color: textSecondary, labelColor: textMuted),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: 100 * index))
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.15, curve: Curves.easeOut);
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color? labelColor;
  const _StatChip({required this.label, required this.value, required this.color, this.labelColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: labelColor ?? AppColors.textMuted)),
      ],
    );
  }
}

class AttendanceProgressBar extends StatefulWidget {
  final double percentage;
  final Color color;
  final double height;

  const AttendanceProgressBar({
    super.key,
    required this.percentage,
    required this.color,
    this.height = 8,
  });

  @override
  State<AttendanceProgressBar> createState() => _AttendanceProgressBarState();
}

class _AttendanceProgressBarState extends State<AttendanceProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _widthAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _widthAnim = Tween<double>(begin: 0, end: widget.percentage / 100)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void didUpdateWidget(AttendanceProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percentage != widget.percentage) {
      _widthAnim = Tween<double>(begin: oldWidget.percentage / 100, end: widget.percentage / 100)
          .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
      _controller..reset()..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.height),
      child: Stack(
        children: [
          Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(widget.height),
            ),
          ),
          AnimatedBuilder(
            animation: _widthAnim,
            builder: (_, __) => FractionallySizedBox(
              widthFactor: _widthAnim.value.clamp(0, 1),
              child: Container(
                height: widget.height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [widget.color.withValues(alpha: 0.7), widget.color]),
                  borderRadius: BorderRadius.circular(widget.height),
                  boxShadow: [BoxShadow(color: widget.color.withValues(alpha: 0.4), blurRadius: 6)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
