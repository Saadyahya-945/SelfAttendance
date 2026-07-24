import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/core/utils/attendance_utils.dart';
import 'package:self_attendance/data/models/subject_model.dart';
import 'package:self_attendance/data/models/attendance_record.dart';
import 'package:self_attendance/data/providers/subject_provider.dart';
import 'package:self_attendance/data/providers/settings_provider.dart';
import 'package:self_attendance/presentation/screens/dashboard/widgets/subject_card.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';
import 'package:self_attendance/presentation/widgets/neumorphic_card.dart';

class SubjectDetailScreen extends StatefulWidget {
  final SubjectModel subject;
  const SubjectDetailScreen({super.key, required this.subject});
  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AttendanceProvider>();
      provider.listenToSubjectAttendance(widget.subject.id);
    });
  }

  Color _statusColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present: return AppColors.present;
      case AttendanceStatus.absent: return AppColors.absent;
      case AttendanceStatus.cancelled: return AppColors.cancelled;
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = context.watch<AttendanceProvider>();
    final subjectProvider = context.watch<SubjectProvider>();
    final settings = context.watch<SettingsProvider>();
    final stats = subjectProvider.getStatsForSubject(widget.subject.id);
    final calMap = attendanceProvider.getCalendarMap(widget.subject.id);
    final todayStatus = attendanceProvider.getTodayStatus(widget.subject.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.subject.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context, subjectProvider),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // Stats header
          if (stats != null) ...[
            _buildStatsSection(stats, settings.targetAttendancePct).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 16),
          ],

          // Today's marking
          _buildMarkTodaySection(todayStatus, attendanceProvider).animate(delay: 100.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 16),

          // Calendar
          _buildCalendar(calMap).animate(delay: 200.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 16),

          // Selected day controls
          _buildSelectedDayControls(attendanceProvider, calMap).animate(delay: 300.ms).fadeIn(duration: 400.ms),

          const AppFooter(),
        ],
      ),
    );
  }

  Widget _buildStatsSection(SubjectStats stats, double target) {
    final pct = stats.attendancePercentage;
    final color = AppColors.attendanceColor(pct);
    final bunkMessage = AttendanceUtils.getBunkMessage(
        present: stats.presentCount, absent: stats.absentCount, targetPct: target);

    return NeumorphicCard(
      glowing: pct >= target,
      glowColor: color.withValues(alpha: 0.3),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCircle('Present', stats.presentCount, AppColors.present),
              _buildPercentCircle(pct, color),
              _buildStatCircle('Absent', stats.absentCount, AppColors.absent),
            ],
          ),
          const SizedBox(height: 16),
          AttendanceProgressBar(percentage: pct, color: color),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Text(bunkMessage,
                style: GoogleFonts.poppins(fontSize: 12, color: color, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.school_rounded, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(stats.subject.teacherName,
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(width: 12),
              const Icon(Icons.repeat_rounded, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text('${stats.subject.weeklyFrequency}x/week',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCircle(String label, int count, Color color) {
    return Column(children: [
      Container(
        width: 60, height: 60,
        decoration: BoxDecoration(shape: BoxShape.circle,
            color: color.withValues(alpha: 0.1),
            border: Border.all(color: color.withValues(alpha: 0.4), width: 2)),
        child: Center(child: Text('$count', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: color))),
      ),
      const SizedBox(height: 6),
      Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
    ]);
  }

  Widget _buildPercentCircle(double pct, Color color) {
    return Column(children: [
      Container(
        width: 88, height: 88,
        decoration: BoxDecoration(shape: BoxShape.circle,
            gradient: RadialGradient(colors: [color.withValues(alpha: 0.15), Colors.transparent]),
            border: Border.all(color: color, width: 3),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 16)]),
        child: Center(child: Text('${pct.toStringAsFixed(1)}%',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: color))),
      ),
      const SizedBox(height: 6),
      Text('Attendance', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
    ]);
  }

  Widget _buildMarkTodaySection(AttendanceStatus? todayStatus, AttendanceProvider provider) {
    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.today_rounded, color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            Text("Today's Attendance", style: GoogleFonts.poppins(fontSize: 14,
                fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _markButton('Present', AppConstants.statusPresent,
                todayStatus == AttendanceStatus.present, AppColors.present, provider)),
            const SizedBox(width: 8),
            Expanded(child: _markButton('Absent', AppConstants.statusAbsent,
                todayStatus == AttendanceStatus.absent, AppColors.absent, provider)),
            const SizedBox(width: 8),
            Expanded(child: _markButton('Cancelled', AppConstants.statusCancelled,
                todayStatus == AttendanceStatus.cancelled, AppColors.cancelled, provider)),
          ]),
        ],
      ),
    );
  }

  Widget _markButton(String label, String status, bool isSelected, Color color, AttendanceProvider provider) {
    return GestureDetector(
      onTap: () async {
        final statusEnum = status == AppConstants.statusPresent
            ? AttendanceStatus.present
            : status == AppConstants.statusAbsent
                ? AttendanceStatus.absent
                : AttendanceStatus.cancelled;
        await provider.markAttendance(
            subjectId: widget.subject.id, date: DateTime.now(), status: statusEnum);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? color : AppColors.border, width: isSelected ? 2 : 1),
        ),
        child: Center(
          child: Text(label, style: GoogleFonts.poppins(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: isSelected ? color : AppColors.textMuted,
          )),
        ),
      ),
    );
  }

  Widget _buildCalendar(Map<DateTime, AttendanceStatus> calMap) {
    return NeumorphicCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: TableCalendar(
        availableGestures: AvailableGestures.horizontalSwipe,
        firstDay: DateTime(2020),
        lastDay: DateTime.now().add(const Duration(days: 365)),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selected, focused) {
          setState(() { _selectedDay = selected; _focusedDay = focused; });
        },
        onPageChanged: (focused) => setState(() => _focusedDay = focused),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13),
          defaultTextStyle: GoogleFonts.poppins(color: AppColors.textPrimary, fontSize: 13),
          todayDecoration: BoxDecoration(color: AppColors.primarySoft,
              shape: BoxShape.circle, border: Border.all(color: AppColors.primary, width: 1.5)),
          todayTextStyle: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13),
          selectedDecoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
          selectedTextStyle: GoogleFonts.poppins(color: AppColors.background, fontWeight: FontWeight.w600, fontSize: 13),
          markerDecoration: const BoxDecoration(color: Colors.transparent),
        ),
        headerStyle: HeaderStyle(
          titleCentered: true, formatButtonVisible: false,
          titleTextStyle: GoogleFonts.poppins(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 15),
          leftChevronIcon: const Icon(Icons.chevron_left_rounded, color: AppColors.primary),
          rightChevronIcon: const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
          weekendStyle: GoogleFonts.poppins(color: AppColors.textMuted, fontSize: 12),
        ),
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, focusedDay) {
            final key = DateTime(day.year, day.month, day.day);
            final status = calMap[key];
            if (status == null) return null;
            final color = _statusColor(status);
            return Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.2), shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5)),
              child: Center(child: Text('${day.day}',
                  style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.w600, fontSize: 13))),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSelectedDayControls(
      AttendanceProvider provider, Map<DateTime, AttendanceStatus> calMap) {
    final key = DateTime(_selectedDay.year, _selectedDay.month, _selectedDay.day);
    final existing = calMap[key];

    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Selected: ${_formatDate(_selectedDay)}',
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _markButtonForDate('Present', AppConstants.statusPresent,
                existing == AttendanceStatus.present, AppColors.present, provider)),
            const SizedBox(width: 8),
            Expanded(child: _markButtonForDate('Absent', AppConstants.statusAbsent,
                existing == AttendanceStatus.absent, AppColors.absent, provider)),
            const SizedBox(width: 8),
            Expanded(child: _markButtonForDate('Cancelled', AppConstants.statusCancelled,
                existing == AttendanceStatus.cancelled, AppColors.cancelled, provider)),
          ]),
        ],
      ),
    );
  }

  Widget _markButtonForDate(String label, String status, bool isSelected, Color color, AttendanceProvider provider) {
    return GestureDetector(
      onTap: () async {
        final statusEnum = status == AppConstants.statusPresent
            ? AttendanceStatus.present
            : status == AppConstants.statusAbsent
                ? AttendanceStatus.absent
                : AttendanceStatus.cancelled;
        await provider.markAttendance(subjectId: widget.subject.id, date: _selectedDay, status: statusEnum);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? color : AppColors.border, width: isSelected ? 2 : 1),
        ),
        child: Center(child: Text(label,
            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600,
                color: isSelected ? color : AppColors.textMuted))),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _confirmDelete(BuildContext context, SubjectProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Subject?', style: GoogleFonts.poppins()),
        content: Text('This will delete "${widget.subject.name}" and all its attendance records permanently.',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.deleteSubject(widget.subject.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.absent)),
          ),
        ],
      ),
    );
  }
}

