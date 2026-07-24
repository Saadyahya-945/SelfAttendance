import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/data/models/timetable_slot.dart';
import 'package:self_attendance/data/providers/subject_provider.dart';
import 'package:self_attendance/data/services/local_storage_service.dart';
import 'package:self_attendance/presentation/widgets/app_footer.dart';
import 'package:self_attendance/presentation/widgets/neumorphic_card.dart';
import 'package:self_attendance/presentation/widgets/glow_button.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});
  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final LocalStorageService _storageService = LocalStorageService();
  StreamSubscription<List<TimetableSlot>>? _timetableSub;
  List<TimetableSlot> _slots = [];
  bool _loading = true;
  final List<String> _days = AppConstants.daysOfWeek;

  String get _userId => context.read<SubjectProvider>().userId;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now().weekday - 1;
    _tabController = TabController(length: _days.length, vsync: this,
        initialIndex: today.clamp(0, 5));
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSlots());
  }

  @override
  void dispose() {
    _timetableSub?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _loadSlots() {
    _timetableSub?.cancel();
    _timetableSub = _storageService.timetableStream().listen((slots) {
      if (mounted) setState(() { _slots = slots; _loading = false; });
    });
  }

  List<TimetableSlot> _slotsForDay(String day) {
    final list = _slots.where((s) => s.day == day).toList();
    list.sort((a, b) => (a.startHour * 60 + a.startMinute).compareTo(b.startHour * 60 + b.startMinute));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        title: const Text('Timetable'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: AppColors.getSurface(context),
            child: TabBar(
              controller: _tabController, isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.primary, indicatorWeight: 2.5,
              labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
              unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
              labelColor: AppColors.primary, unselectedLabelColor: AppColors.getTextMuted(context),
              tabs: _days.map((d) => Tab(text: d.substring(0, 3))).toList(),
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(controller: _tabController,
              children: _days.map((day) => _buildDayView(day)).toList()),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSlotSheet(context),
        backgroundColor: AppColors.primary, foregroundColor: AppColors.background,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildDayView(String day) {
    final slots = _slotsForDay(day);
    if (slots.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.event_busy_rounded, color: AppColors.textMuted, size: 56),
        const SizedBox(height: 16),
        Text('No classes on $day', style: GoogleFonts.poppins(fontSize: 16,
            color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Text('Tap + to add a class slot', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
      ]));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        ...slots.asMap().entries.map((e) => _buildSlotCard(e.value, e.key)),
        const AppFooter(),
      ],
    );
  }

  Widget _buildSlotCard(TimetableSlot slot, int index) {
    return NeumorphicCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(slot.startTime, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
            const SizedBox(height: 2),
            Text(slot.endTime, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
          ]),
          const SizedBox(width: 16),
          Container(width: 2, height: 52, decoration: BoxDecoration(
              gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(slot.subjectName, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
            if (slot.room.isNotEmpty)
              Row(children: [
                const Icon(Icons.room_rounded, color: AppColors.textMuted, size: 13),
                const SizedBox(width: 4),
                Text(slot.room, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
              ]),
          ])),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textMuted, size: 20),
            onPressed: () => _storageService.deleteTimetableSlot(slot.id),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: 80 * index))
        .fadeIn(duration: 300.ms).slideX(begin: 0.1);
  }

  void _showAddSlotSheet(BuildContext context) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
        builder: (_) => _AddSlotSheet(
          userId: _userId, subjects: context.read<SubjectProvider>().subjects,
          onAdd: (slot) async => await _storageService.addTimetableSlot(slot),
        ));
  }
}

class _AddSlotSheet extends StatefulWidget {
  final String userId;
  final List<dynamic> subjects;
  final Future<void> Function(TimetableSlot) onAdd;
  const _AddSlotSheet({required this.userId, required this.subjects, required this.onAdd});
  @override
  State<_AddSlotSheet> createState() => _AddSlotSheetState();
}

class _AddSlotSheetState extends State<_AddSlotSheet> {
  final _uuid = const Uuid();
  final _roomCtrl = TextEditingController();
  String? _selectedSubjectId;
  String _selectedSubjectName = '';
  String _selectedDay = 'Monday';
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  bool _isSubmitting = false;

  @override
  void dispose() { _roomCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      decoration: const BoxDecoration(color: AppColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              Text('Add Class Slot', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _selectedSubjectId, dropdownColor: AppColors.cardElevated,
                decoration: const InputDecoration(hintText: 'Select subject',
                    prefixIcon: Icon(Icons.book_rounded, color: AppColors.textMuted, size: 20)),
                style: GoogleFonts.poppins(color: AppColors.textPrimary, fontSize: 14),
                items: widget.subjects.map((s) => DropdownMenuItem(value: s.id as String, child: Text(s.name as String))).toList(),
                onChanged: (v) {
                  final subj = widget.subjects.firstWhere((s) => s.id == v);
                  setState(() { _selectedSubjectId = v; _selectedSubjectName = subj.name as String; });
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedDay, dropdownColor: AppColors.cardElevated,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_today_rounded, color: AppColors.textMuted, size: 20)),
                style: GoogleFonts.poppins(color: AppColors.textPrimary, fontSize: 14),
                items: AppConstants.daysOfWeek.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                onChanged: (v) => setState(() => _selectedDay = v!),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _timePicker('Start', _startTime, (t) => setState(() => _startTime = t))),
                const SizedBox(width: 12),
                Expanded(child: _timePicker('End', _endTime, (t) => setState(() => _endTime = t))),
              ]),
              const SizedBox(height: 14),
              TextFormField(controller: _roomCtrl, style: GoogleFonts.poppins(color: AppColors.textPrimary, fontSize: 14),
                  decoration: const InputDecoration(labelText: 'Room / Location (optional)',
                      prefixIcon: Icon(Icons.room_rounded, color: AppColors.textMuted, size: 20))),
              const SizedBox(height: 24),
              GlowButton(label: 'Add Slot', width: double.infinity, isLoading: _isSubmitting,
                  icon: Icons.add_rounded, onPressed: _selectedSubjectId == null ? null : _submit),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timePicker(String label, TimeOfDay time, ValueChanged<TimeOfDay> onChanged) {
    return GestureDetector(
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time,
            builder: (context, child) => Theme(
              data: Theme.of(context).copyWith(colorScheme: const ColorScheme.dark(primary: AppColors.primary, surface: AppColors.card)),
              child: child!,
            ));
        if (picked != null) onChanged(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          const Icon(Icons.access_time_rounded, color: AppColors.textMuted, size: 18),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted)),
            Text(time.format(context), style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ]),
        ]),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    final slot = TimetableSlot(
      id: _uuid.v4(), subjectId: _selectedSubjectId!, subjectName: _selectedSubjectName,
      day: _selectedDay, startHour: _startTime.hour, startMinute: _startTime.minute,
      endHour: _endTime.hour, endMinute: _endTime.minute, room: _roomCtrl.text.trim(), userId: widget.userId,
    );
    await widget.onAdd(slot);
    if (mounted) Navigator.pop(context);
  }
}
