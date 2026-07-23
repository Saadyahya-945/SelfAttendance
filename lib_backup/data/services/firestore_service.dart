import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:self_attendance/data/models/subject_model.dart';
import 'package:self_attendance/data/models/attendance_record.dart';
import 'package:self_attendance/data/models/timetable_slot.dart';
import 'package:self_attendance/core/constants/app_constants.dart';
import 'package:self_attendance/core/utils/date_utils.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _subjectsRef(String uid) =>
      _db.collection(AppConstants.usersCollection)
         .doc(uid)
         .collection(AppConstants.subjectsCollection);

  Stream<List<SubjectModel>> subjectsStream(String uid) {
    return _subjectsRef(uid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => SubjectModel.fromDocument(d)).toList());
  }

  Future<String> addSubject(String uid, SubjectModel subject) async {
    final docRef = await _subjectsRef(uid).add(subject.toMap());
    return docRef.id;
  }

  Future<void> updateSubject(String uid, SubjectModel subject) async {
    await _subjectsRef(uid).doc(subject.id).update(subject.toMap());
  }

  Future<void> deleteSubject(String uid, String subjectId) async {
    final attRef = _attendanceRef(uid, subjectId);
    final snap = await attRef.get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_subjectsRef(uid).doc(subjectId));
    await batch.commit();
  }

  CollectionReference<Map<String, dynamic>> _attendanceRef(
          String uid, String subjectId) =>
      _db
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .collection(AppConstants.subjectsCollection)
          .doc(subjectId)
          .collection(AppConstants.attendanceCollection);

  Stream<List<AttendanceRecord>> attendanceStream(
      String uid, String subjectId) {
    return _attendanceRef(uid, subjectId)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => AttendanceRecord.fromDocument(d)).toList());
  }

  Future<List<AttendanceRecord>> getAttendanceForMonth(
      String uid, String subjectId, DateTime month) async {
    final start = AppDateUtils.startOfMonth(month);
    final end = AppDateUtils.endOfMonth(month);
    final snap = await _attendanceRef(uid, subjectId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date',
            isLessThanOrEqualTo:
                Timestamp.fromDate(end.add(const Duration(days: 1))))
        .get();
    return snap.docs.map((d) => AttendanceRecord.fromDocument(d)).toList();
  }

  Future<void> markAttendance(
      String uid, String subjectId, AttendanceRecord record) async {
    await _attendanceRef(uid, subjectId).doc(record.id).set(record.toMap());
  }

  Future<void> deleteAttendance(
      String uid, String subjectId, String recordId) async {
    await _attendanceRef(uid, subjectId).doc(recordId).delete();
  }

  Future<SubjectStats> getSubjectStats(String uid, SubjectModel subject) async {
    final snap = await _attendanceRef(uid, subject.id).get();
    final records =
        snap.docs.map((d) => AttendanceRecord.fromDocument(d)).toList();
    int present = 0, absent = 0, cancelled = 0;
    for (final r in records) {
      if (r.isPresent) present++;
      else if (r.isAbsent) absent++;
      else if (r.isCancelled) cancelled++;
    }
    return SubjectStats(
      subject: subject,
      presentCount: present,
      absentCount: absent,
      cancelledCount: cancelled,
    );
  }

  Future<List<SubjectStats>> getAllSubjectStats(
      String uid, List<SubjectModel> subjects) async {
    return Future.wait(subjects.map((s) => getSubjectStats(uid, s)));
  }

  CollectionReference<Map<String, dynamic>> _timetableRef(String uid) =>
      _db.collection(AppConstants.usersCollection)
         .doc(uid)
         .collection(AppConstants.timetableCollection);

  Stream<List<TimetableSlot>> timetableStream(String uid) {
    return _timetableRef(uid).snapshots().map(
        (snap) => snap.docs.map((d) => TimetableSlot.fromDocument(d)).toList());
  }

  Future<void> addTimetableSlot(String uid, TimetableSlot slot) async {
    await _timetableRef(uid).doc(slot.id).set(slot.toMap());
  }

  Future<void> deleteTimetableSlot(String uid, String slotId) async {
    await _timetableRef(uid).doc(slotId).delete();
  }

  Future<void> saveUserProfile(String uid, Map<String, dynamic> data) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .set(data, SetOptions(merge: true));
  }
}
