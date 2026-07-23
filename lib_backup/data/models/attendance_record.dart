import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:self_attendance/core/constants/app_constants.dart';

enum AttendanceStatus { present, absent, cancelled }

extension AttendanceStatusExt on AttendanceStatus {
  String get value {
    switch (this) {
      case AttendanceStatus.present:
        return AppConstants.statusPresent;
      case AttendanceStatus.absent:
        return AppConstants.statusAbsent;
      case AttendanceStatus.cancelled:
        return AppConstants.statusCancelled;
    }
  }

  static AttendanceStatus fromString(String value) {
    switch (value) {
      case AppConstants.statusPresent:
        return AttendanceStatus.present;
      case AppConstants.statusAbsent:
        return AttendanceStatus.absent;
      default:
        return AttendanceStatus.cancelled;
    }
  }
}

class AttendanceRecord {
  final String id;
  final String subjectId;
  final DateTime date;
  final AttendanceStatus status;
  final String? note;

  const AttendanceRecord({
    required this.id,
    required this.subjectId,
    required this.date,
    required this.status,
    this.note,
  });

  bool get isPresent => status == AttendanceStatus.present;
  bool get isAbsent => status == AttendanceStatus.absent;
  bool get isCancelled => status == AttendanceStatus.cancelled;

  Map<String, dynamic> toMap() {
    return {
      'subjectId': subjectId,
      'date': Timestamp.fromDate(date),
      'status': status.value,
      'note': note,
    };
  }

  factory AttendanceRecord.fromMap(String id, Map<String, dynamic> map) {
    return AttendanceRecord(
      id: id,
      subjectId: map['subjectId'] ?? '',
      date: map['date'] != null
          ? (map['date'] as Timestamp).toDate()
          : DateTime.now(),
      status: AttendanceStatusExt.fromString(map['status'] ?? ''),
      note: map['note'],
    );
  }

  factory AttendanceRecord.fromDocument(DocumentSnapshot doc) {
    return AttendanceRecord.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  AttendanceRecord copyWith({
    String? id,
    String? subjectId,
    DateTime? date,
    AttendanceStatus? status,
    String? note,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      date: date ?? this.date,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }
}
