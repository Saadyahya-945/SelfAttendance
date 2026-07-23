import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:self_attendance/data/models/subject_model.dart';
import 'package:self_attendance/data/models/attendance_record.dart';
import 'package:self_attendance/data/services/firestore_service.dart';
import 'package:self_attendance/core/utils/date_utils.dart';

class SubjectProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final _uuid = const Uuid();

  List<SubjectModel> _subjects = [];
  List<SubjectStats> _allStats = [];
  bool _isLoading = false;
  String? _error;
  String _userId = '';

  List<SubjectModel> get subjects => _subjects;
  List<SubjectStats> get allStats => _allStats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get userId => _userId;

  void initialize(String userId) {
    _userId = userId;
    _listenToSubjects();
  }

  void _listenToSubjects() {
    if (_userId.isEmpty) return;
    _isLoading = true;
    notifyListeners();
    _firestoreService.subjectsStream(_userId).listen(
      (subjects) async {
        _subjects = subjects;
        await _refreshStats();
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Failed to load subjects';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> _refreshStats() async {
    if (_subjects.isEmpty) {
      _allStats = [];
      return;
    }
    _allStats = await _firestoreService.getAllSubjectStats(_userId, _subjects);
  }

  Future<void> addSubject({
    required String name,
    required String code,
    required String teacherName,
    required int weeklyFrequency,
  }) async {
    try {
      final subject = SubjectModel(
        id: _uuid.v4(),
        name: name,
        code: code,
        teacherName: teacherName,
        weeklyFrequency: weeklyFrequency,
        userId: _userId,
        createdAt: DateTime.now(),
      );
      await _firestoreService.addSubject(_userId, subject);
    } catch (e) {
      _error = 'Failed to add subject';
      notifyListeners();
    }
  }

  Future<void> deleteSubject(String subjectId) async {
    try {
      await _firestoreService.deleteSubject(_userId, subjectId);
    } catch (e) {
      _error = 'Failed to delete subject';
      notifyListeners();
    }
  }

  SubjectStats? getStatsForSubject(String subjectId) {
    try {
      return _allStats.firstWhere((s) => s.subject.id == subjectId);
    } catch (_) {
      return null;
    }
  }
}

class AttendanceProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  Map<String, List<AttendanceRecord>> _records = {};
  String _userId = '';

  void initialize(String userId) {
    _userId = userId;
  }

  void listenToSubjectAttendance(String subjectId) {
    _firestoreService.attendanceStream(_userId, subjectId).listen((records) {
      _records[subjectId] = records;
      notifyListeners();
    });
  }

  List<AttendanceRecord> getRecordsForSubject(String subjectId) =>
      _records[subjectId] ?? [];

  Map<DateTime, AttendanceStatus> getCalendarMap(String subjectId) {
    final records = getRecordsForSubject(subjectId);
    final map = <DateTime, AttendanceStatus>{};
    for (final r in records) {
      final day = DateTime(r.date.year, r.date.month, r.date.day);
      map[day] = r.status;
    }
    return map;
  }

  Future<List<AttendanceRecord>> getMonthRecords(
      String subjectId, DateTime month) async {
    return _firestoreService.getAttendanceForMonth(_userId, subjectId, month);
  }

  Future<void> markAttendance({
    required String subjectId,
    required DateTime date,
    required AttendanceStatus status,
  }) async {
    final dateStr = AppDateUtils.formatDate(date);
    final record = AttendanceRecord(
      id: dateStr,
      subjectId: subjectId,
      date: date,
      status: status,
    );
    await _firestoreService.markAttendance(_userId, subjectId, record);
  }

  AttendanceStatus? getTodayStatus(String subjectId) {
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    return getCalendarMap(subjectId)[todayKey];
  }
}
