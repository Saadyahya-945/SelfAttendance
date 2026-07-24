import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/data/providers/auth_provider.dart';
import 'package:self_attendance/data/providers/subject_provider.dart';
import 'package:self_attendance/presentation/screens/dashboard/widgets/subject_card.dart';
import 'package:self_attendance/presentation/screens/timetable/timetable_screen.dart';
import 'package:self_attendance/presentation/screens/bunk_calculator/bunk_calculator_screen.dart';
import 'package:self_attendance/presentation/screens/reports/report_screen.dart';
import 'package:self_attendance/presentation/screens/settings/settings_screen.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';
import 'package:self_attendance/presentation/widgets/bottom_nav_bar.dart';
import 'package:self_attendance/presentation/widgets/glow_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _screens = const [
    _DashboardTab(),
    TimetableScreen(),
    BunkCalculatorScreen(),
    ReportScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        child: Column(children: [
          _buildHeader(context),
          Expanded(child: _buildBody(context)),
        ]),
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final displayName = auth.firstName.isNotEmpty ? auth.firstName : 'Student';
    final textPrimary = AppColors.getTextPrimary(context);
    final textSecondary = AppColors.getTextSecondary(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hello, $displayName 👋',
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700,
                        color: textPrimary)),
                Text('Track your attendance below',
                    style: GoogleFonts.poppins(fontSize: 13, color: textSecondary)),
              ],
            ),
          ),
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2),
              gradient: AppColors.primaryGradient,
            ),
            child: _avatarFallback(auth.userName),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _avatarFallback(String name) {
    return Center(
      child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'S',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700,
              color: AppColors.background)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final provider = context.watch<SubjectProvider>();
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (provider.allStats.isEmpty) return _buildEmptyState(context);
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.card,
      onRefresh: () async {},
      child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          _buildSummaryBanner(context),
          const SizedBox(height: 8),
          ...provider.allStats.asMap().entries.map(
                (entry) => SubjectCard(
                  stats: entry.value,
                  index: entry.key,
                  onTap: () => Navigator.pushNamed(context,
                      AppConstants.subjectDetailRoute,
                      arguments: entry.value.subject),
                ),
              ),
          const AppFooter(),
        ],
      ),
    );
  }

  Widget _buildSummaryBanner(BuildContext context) {
    final stats = context.watch<SubjectProvider>().allStats;
    final totalSubjects = stats.length;
    final avgPct = totalSubjects == 0
        ? 0.0
        : stats.map((s) => s.attendancePercentage).reduce((a, b) => a + b) / totalSubjects;
    final lowCount = stats.where((s) => s.attendancePercentage < 75).length;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0D1E2F), Color(0xFF111827)],
            begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderGlow, width: 1.2),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.1), blurRadius: 20)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BannerStat(label: 'Subjects', value: '$totalSubjects', color: AppColors.primary),
          Container(width: 1, height: 40, color: AppColors.border),
          _BannerStat(label: 'Avg Attendance',
              value: '${avgPct.toStringAsFixed(1)}%',
              color: AppColors.attendanceColor(avgPct)),
          Container(width: 1, height: 40, color: AppColors.border),
          _BannerStat(label: 'Low Attendance', value: '$lowCount',
              color: lowCount > 0 ? AppColors.absent : AppColors.success),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1);
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primarySoft,
              border: Border.all(color: AppColors.borderGlow, width: 1.5),
            ),
            child: const Icon(Icons.book_outlined, color: AppColors.primary, size: 48),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 2.seconds),
          const SizedBox(height: 24),
          Text('No Subjects Yet',
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('Tap the + button to add your first subject',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center),
          const AppFooter(),
        ],
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return GestureDetector(
      onTap: () => _showAddSubjectSheet(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF73C6FF), Color(0xFF3A9FD8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.45),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_rounded, color: AppColors.background, size: 20),
            const SizedBox(width: 8),
            Text(
              'Add Subject',
              style: GoogleFonts.poppins(
                color: AppColors.background,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSubjectSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddSubjectSheet(),
    );
  }
}

class _BannerStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _BannerStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
      Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary)),
    ]);
  }
}

class _AddSubjectSheet extends StatefulWidget {
  const _AddSubjectSheet();
  @override
  State<_AddSubjectSheet> createState() => _AddSubjectSheetState();
}

class _AddSubjectSheetState extends State<_AddSubjectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _teacherCtrl = TextEditingController();
  int _weeklyFrequency = 3;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _teacherCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    await context.read<SubjectProvider>().addSubject(
      name: _nameCtrl.text.trim(),
      code: _codeCtrl.text.trim(),
      teacherName: _teacherCtrl.text.trim(),
      weeklyFrequency: _weeklyFrequency,
    );
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${_nameCtrl.text.trim()} added!', style: GoogleFonts.poppins()),
        backgroundColor: AppColors.success,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: EdgeInsets.only(bottom: bottomInset),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'Add New Subject',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                _buildField(
                  controller: _nameCtrl,
                  label: 'Subject Name',
                  hint: 'e.g. Analog Electronics',
                  icon: Icons.book_rounded,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: _codeCtrl,
                  label: 'Subject Code',
                  hint: 'e.g. ECE301',
                  icon: Icons.tag_rounded,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: _teacherCtrl,
                  label: 'Teacher Name',
                  hint: 'e.g. Dr. Sharma',
                  icon: Icons.person_rounded,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 20),
                Text(
                  'Weekly Classes: $_weeklyFrequency',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                Slider(
                  value: _weeklyFrequency.toDouble(),
                  min: 1,
                  max: 7,
                  divisions: 6,
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.border,
                  label: '$_weeklyFrequency classes/week',
                  onChanged: (v) => setState(() => _weeklyFrequency = v.toInt()),
                ),
                const SizedBox(height: 20),
                GlowButton(
                  label: 'Add Subject',
                  width: double.infinity,
                  isLoading: _isSubmitting,
                  icon: Icons.add_rounded,
                  onPressed: _isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget _buildField({required TextEditingController controller, required String label,
      required String hint, required IconData icon, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      style: GoogleFonts.poppins(color: AppColors.textPrimary, fontSize: 14),
      validator: validator,
      decoration: InputDecoration(labelText: label, hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20)),
    );
  }
}
