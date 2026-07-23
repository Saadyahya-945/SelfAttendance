import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/data/models/subject_model.dart';
import 'package:self_attendance/data/providers/auth_provider.dart';
import 'package:self_attendance/data/providers/subject_provider.dart';
import 'package:self_attendance/data/services/pdf_service.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';
import 'package:self_attendance/presentation/widgets/neumorphic_card.dart';
import 'package:self_attendance/presentation/widgets/glow_button.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime _selectedMonth = DateTime.now();
  final Set<String> _selectedSubjectIds = {};
  bool _selectAll = true;
  bool _isGenerating = false;
  final PdfService _pdfService = PdfService();

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<SubjectProvider>().allStats;
    if (_selectAll) {
      _selectedSubjectIds.clear();
      _selectedSubjectIds.addAll(stats.map((s) => s.subject.id));
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Attendance Report')),
      body: stats.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                    children: [
                      _buildMonthPicker(),
                      const SizedBox(height: 16),
                      _buildSubjectSelector(stats),
                      const SizedBox(height: 8),
                      _buildPreview(stats),
                      const AppFooter(),
                    ],
                  ),
                ),
                _buildExportBar(stats),
              ],
            ),
    );
  }

  Widget _buildMonthPicker() {
    return NeumorphicCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded, color: AppColors.primary),
            onPressed: () => setState(() {
              _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
            }),
          ),
          Text('${_monthName(_selectedMonth.month)} ${_selectedMonth.year}',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
            onPressed: () => setState(() {
              _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
            }),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildSubjectSelector(List<SubjectStats> stats) {
    return NeumorphicCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Select Subjects',
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              Row(
                children: [
                  Text('All', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                  Switch(value: _selectAll, onChanged: (v) => setState(() {
                    _selectAll = v;
                    if (v) {
                      _selectedSubjectIds.clear();
                      _selectedSubjectIds.addAll(stats.map((s) => s.subject.id));
                    }
                  })),
                ],
              ),
            ],
          ),
          if (!_selectAll)
            ...stats.map((s) => CheckboxListTile(
              dense: true,
              value: _selectedSubjectIds.contains(s.subject.id),
              activeColor: AppColors.primary,
              title: Text(s.subject.name, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary)),
              subtitle: Text(s.subject.code, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
              onChanged: (v) => setState(() {
                if (v == true) {
                  _selectedSubjectIds.add(s.subject.id);
                } else {
                  _selectedSubjectIds.remove(s.subject.id);
                }
              }),
            )),
        ],
      ),
    );
  }

  Widget _buildPreview(List<SubjectStats> stats) {
    final filtered = stats.where((s) => _selectedSubjectIds.contains(s.subject.id)).toList();
    return NeumorphicCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Report Preview',
              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          _tableRow('Subject', 'P', 'A', 'C', '%', isHeader: true),
          const Divider(color: AppColors.border, height: 12),
          ...filtered.map((s) => _tableRow(s.subject.name, '${s.presentCount}',
              '${s.absentCount}', '${s.cancelledCount}',
              '${s.attendancePercentage.toStringAsFixed(1)}%',
              color: AppColors.attendanceColor(s.attendancePercentage))),
        ],
      ),
    );
  }

  Widget _tableRow(String subject, String present, String absent, String cancelled, String pct,
      {bool isHeader = false, Color? color}) {
    final style = GoogleFonts.poppins(
      fontSize: isHeader ? 11 : 12,
      fontWeight: isHeader ? FontWeight.w600 : FontWeight.w400,
      color: isHeader ? AppColors.primary : AppColors.textPrimary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(subject, style: style, maxLines: 1, overflow: TextOverflow.ellipsis)),
          Expanded(child: Text(present, style: style.copyWith(color: isHeader ? null : AppColors.present), textAlign: TextAlign.center)),
          Expanded(child: Text(absent, style: style.copyWith(color: isHeader ? null : AppColors.absent), textAlign: TextAlign.center)),
          Expanded(child: Text(cancelled, style: style.copyWith(color: isHeader ? null : AppColors.cancelled), textAlign: TextAlign.center)),
          Expanded(child: Text(pct, style: style.copyWith(color: isHeader ? null : color), textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  Widget _buildExportBar(List<SubjectStats> stats) {
    final filtered = stats.where((s) => _selectedSubjectIds.contains(s.subject.id)).toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border))),
      child: GlowButton(
        label: _isGenerating ? 'Generating PDF...' : 'Export Report as PDF',
        width: double.infinity, isLoading: _isGenerating, icon: Icons.picture_as_pdf_rounded,
        onPressed: filtered.isEmpty ? null : () => _exportPdf(filtered),
      ),
    );
  }

  Future<void> _exportPdf(List<SubjectStats> stats) async {
    setState(() => _isGenerating = true);
    try {
      final auth = context.read<AuthProvider>();
      final file = await _pdfService.generateAttendanceReport(
        studentName: auth.userName, studentEmail: auth.userEmail,
        month: _selectedMonth, stats: stats,
      );
      await _pdfService.sharePdf(file);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to generate PDF: $e', style: GoogleFonts.poppins()),
          backgroundColor: AppColors.absent,
        ));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.picture_as_pdf_rounded, color: AppColors.textMuted, size: 60),
          const SizedBox(height: 16),
          Text('No subjects to report', style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text('Add subjects from the Home tab', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const names = ['', 'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'];
    return names[month];
  }
}
