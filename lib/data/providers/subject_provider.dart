import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:self_attendance/data/models/subject_model.dart';
import 'package:self_attendance/data/models/attendance_record.dart';
import 'package:self_attendance/data/services/local_storage_service.dart';
import 'package:self_attendance/core/utils/date_utils.dart';

class SubjectProvider extends ChangeNotifier {
  final LocalStorageService _storageService = LocalStorageService();
  final _uuid = const Uuid();

  List<SubjectModel> _subjects = [];
  List<SubjectStats> _allStats = [];
  bool _isLoading = false;
  String? _error;
  String _userId = '';

  // Stream subscription management
  StreamSubscription<List<SubjectModel>>? _subjectsSubscription;
  final Map<String, StreamSubscription<List<AttendanceRecord>>> _attendanceSubs = {};
  final Map<String, List<AttendanceRecord>> _attendanceCache = {};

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
    _isLoading = true;
    notifyListeners();

    _subjectsSubscription?.cancel();
    _subjectsSubscription = _storageService.subjectsStream.listen(
      (subjects) {
        _subjects = subjects;
        _isLoading = false;
        _syncAttendanceListeners();
        notifyListeners();
      },
      onError: (e) {
        _error = 'Failed to load subjects';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Adds listeners for new subjects, cancels listeners for deleted subjects.
  void _syncAttendanceListeners() {
    final currentIds = _subjects.map((s) => s.id).toSet();
    final listeningIds = _attendanceSubs.keys.toSet();

    // Cancel subscriptions for deleted subjects
    final removedIds = listeningIds.difference(currentIds);
    for (final id in removedIds) {
      _attendanceSubs[id]?.cancel();
      _attendanceSubs.remove(id);
      _attendanceCache.remove(id);
    }

    // Add subscriptions for new subjects only
    final addedIds = currentIds.difference(listeningIds);
    for (final subject in _subjects.where((s) => addedIds.contains(s.id))) {
      _attendanceSubs[subject.id] = _storageService
          .attendanceStream(subject.id)
          .listen((records) {
        _attendanceCache[subject.id] = records;
        _rebuildStats();
      });
    }

    // Immediately rebuild with current cache (handles deletion instantly)
    _rebuildStats();
  }

  void _rebuildStats() {
    _allStats = _subjects.map((subject) {
      final records = _attendanceCache[subject.id] ?? [];
      int present = 0, absent = 0, cancelled = 0;
      for (final r in records) {
        if (r.isPresent) {
          present++;
        } else if (r.isAbsent) {
          absent++;
        } else if (r.isCancelled) {
          cancelled++;
        }
      }
      return SubjectStats(
        subject: subject,
        presentCount: present,
        absentCount: absent,
        cancelledCount: cancelled,
      );
    }).toList();
    notifyListeners();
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
      await _storageService.addSubject(subject);
    } catch (e) {
      _error = 'Failed to add subject';
      notifyListeners();
    }
  }

  Future<void> deleteSubject(String subjectId) async {
    try {
      _subjects.removeWhere((s) => s.id == subjectId);
      _attendanceSubs[subjectId]?.cancel();
      _attendanceSubs.remove(subjectId);
      _attendanceCache.remove(subjectId);
      _rebuildStats();

      await _storageService.deleteSubject(subjectId);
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

  @override
  void dispose() {
    _subjectsSubscription?.cancel();
    for (final sub in _attendanceSubs.values) {
      sub.cancel();
    }
    super.dispose();
  }
}

class AttendanceProvider extends ChangeNotifier {
  final LocalStorageService _storageService = LocalStorageService();

  final Map<String, List<AttendanceRecord>> _records = {};
  final Map<String, StreamSubscription<List<AttendanceRecord>>> _subs = {};

  void initialize(String userId) {}

  void listenToSubjectAttendance(String subjectId) {
    if (_subs.containsKey(subjectId)) return;
    _subs[subjectId] = _storageService.attendanceStream(subjectId).listen((records) {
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
    return _storageService.getAttendanceForMonth(subjectId, month);
  }

  Future<void> markAttendance({
    required String subjectId,
    required DateTime date,
    required AttendanceStatus status,
  }) async {
    final dateStr = AppDateUtils.formatDate(date);
    final dateKey = DateTime(date.year, date.month, date.day);
    final existing = getCalendarMap(subjectId)[dateKey];

    // Toggle: if same status tapped again → delete (reset)
    if (existing == status) {
      await _storageService.deleteAttendance(subjectId, dateStr);
      _records[subjectId]?.removeWhere((r) => r.id == dateStr);
      notifyListeners();
      return;
    }

    final record = AttendanceRecord(
      id: dateStr,
      subjectId: subjectId,
      date: date,
      status: status,
    );

    final list = List<AttendanceRecord>.from(_records[subjectId] ?? []);
    final idx = list.indexWhere((r) => r.id == dateStr);
    if (idx >= 0) {
      list[idx] = record;
    } else {
      list.add(record);
    }
    _records[subjectId] = list;
    notifyListeners();
    await _storageService.markAttendance(subjectId, record);
  }

  AttendanceStatus? getTodayStatus(String subjectId) {
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    return getCalendarMap(subjectId)[todayKey];
  }

  @override
  void dispose() {
    for (final sub in _subs.values) {
      sub.cancel();
    }
    super.dispose();
  }
}
