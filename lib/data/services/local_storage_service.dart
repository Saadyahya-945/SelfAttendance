import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/data/models/subject_model.dart';
import 'package:self_attendance/data/models/attendance_record.dart';
import 'package:self_attendance/data/models/timetable_slot.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  final _subjectsController = StreamController<List<SubjectModel>>.broadcast();
  final _attendanceControllers = <String, StreamController<List<AttendanceRecord>>>{};
  final _timetableController = StreamController<List<TimetableSlot>>.broadcast();

  // --- Profile Storage ---

  Future<void> saveUserProfile(String firstName, String lastName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefFirstName, firstName.trim());
    await prefs.setString(AppConstants.prefLastName, lastName.trim());
    await prefs.setString(
        AppConstants.prefUserName, '${firstName.trim()} ${lastName.trim()}'.trim());
    if ((prefs.getString(AppConstants.prefUserId) ?? '').isEmpty) {
      await prefs.setString(AppConstants.prefUserId, 'local_user_${DateTime.now().millisecondsSinceEpoch}');
    }
  }

  Future<Map<String, String>> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'firstName': prefs.getString(AppConstants.prefFirstName) ?? '',
      'lastName': prefs.getString(AppConstants.prefLastName) ?? '',
      'fullName': prefs.getString(AppConstants.prefUserName) ?? '',
      'userId': prefs.getString(AppConstants.prefUserId) ?? 'local_user',
    };
  }

  Future<void> clearUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefFirstName);
    await prefs.remove(AppConstants.prefLastName);
    await prefs.remove(AppConstants.prefUserName);
    await prefs.remove(AppConstants.prefUserId);
  }

  // --- Subjects Storage ---

  Stream<List<SubjectModel>> get subjectsStream async* {
    yield await getSubjects();
    yield* _subjectsController.stream;
  }

  Future<List<SubjectModel>> getSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.prefLocalSubjects);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((item) => SubjectModel.fromMap(item['id'] ?? '', Map<String, dynamic>.from(item))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSubjects(List<SubjectModel> subjects) async {
    final prefs = await SharedPreferences.getInstance();
    final list = subjects.map((s) => s.toMap()).toList();
    await prefs.setString(AppConstants.prefLocalSubjects, jsonEncode(list));
    _subjectsController.add(subjects);
  }

  Future<void> addSubject(SubjectModel subject) async {
    final current = await getSubjects();
    current.add(subject);
    await saveSubjects(current);
  }

  Future<void> updateSubject(SubjectModel subject) async {
    final current = await getSubjects();
    final idx = current.indexWhere((s) => s.id == subject.id);
    if (idx >= 0) {
      current[idx] = subject;
      await saveSubjects(current);
    }
  }

  Future<void> deleteSubject(String subjectId) async {
    final current = await getSubjects();
    current.removeWhere((s) => s.id == subjectId);
    await saveSubjects(current);

    // Also delete attendance for this subject
    await saveAttendanceForSubject(subjectId, []);
  }

  // --- Attendance Storage ---

  Stream<List<AttendanceRecord>> attendanceStream(String subjectId) async* {
    yield await getAttendanceForSubject(subjectId);
    if (!_attendanceControllers.containsKey(subjectId)) {
      _attendanceControllers[subjectId] = StreamController<List<AttendanceRecord>>.broadcast();
    }
    yield* _attendanceControllers[subjectId]!.stream;
  }

  Future<List<AttendanceRecord>> getAttendanceForSubject(String subjectId) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('${AppConstants.prefLocalAttendance}_$subjectId');
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((item) => AttendanceRecord.fromMap(item['id'] ?? '', Map<String, dynamic>.from(item))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAttendanceForSubject(String subjectId, List<AttendanceRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final list = records.map((r) => r.toMap()).toList();
    await prefs.setString('${AppConstants.prefLocalAttendance}_$subjectId', jsonEncode(list));
    if (!_attendanceControllers.containsKey(subjectId)) {
      _attendanceControllers[subjectId] = StreamController<List<AttendanceRecord>>.broadcast();
    }
    _attendanceControllers[subjectId]!.add(records);
  }

  Future<void> markAttendance(String subjectId, AttendanceRecord record) async {
    final current = await getAttendanceForSubject(subjectId);
    final idx = current.indexWhere((r) => r.id == record.id);
    if (idx >= 0) {
      current[idx] = record;
    } else {
      current.add(record);
    }
    await saveAttendanceForSubject(subjectId, current);
  }

  Future<void> deleteAttendance(String subjectId, String recordId) async {
    final current = await getAttendanceForSubject(subjectId);
    current.removeWhere((r) => r.id == recordId);
    await saveAttendanceForSubject(subjectId, current);
  }

  Future<List<AttendanceRecord>> getAttendanceForMonth(String subjectId, DateTime month) async {
    final records = await getAttendanceForSubject(subjectId);
    return records.where((r) => r.date.year == month.year && r.date.month == month.month).toList();
  }

  // --- Timetable Storage ---

  Stream<List<TimetableSlot>> timetableStream() async* {
    yield await getTimetableSlots();
    yield* _timetableController.stream;
  }

  Future<List<TimetableSlot>> getTimetableSlots() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.prefLocalTimetable);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((item) => TimetableSlot.fromMap(item['id'] ?? '', Map<String, dynamic>.from(item))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTimetableSlots(List<TimetableSlot> slots) async {
    final prefs = await SharedPreferences.getInstance();
    final list = slots.map((s) => s.toMap()).toList();
    await prefs.setString(AppConstants.prefLocalTimetable, jsonEncode(list));
    _timetableController.add(slots);
  }

  Future<void> addTimetableSlot(TimetableSlot slot) async {
    final current = await getTimetableSlots();
    current.add(slot);
    await saveTimetableSlots(current);
  }

  Future<void> deleteTimetableSlot(String slotId) async {
    final current = await getTimetableSlots();
    current.removeWhere((s) => s.id == slotId);
    await saveTimetableSlots(current);
  }
}
