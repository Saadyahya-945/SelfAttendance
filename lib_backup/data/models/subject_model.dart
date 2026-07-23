import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:self_attendance/core/utils/attendance_utils.dart';

class SubjectModel {
  final String id;
  final String name;
  final String code;
  final String teacherName;
  final int weeklyFrequency;
  final String userId;
  final DateTime createdAt;

  const SubjectModel({
    required this.id,
    required this.name,
    required this.code,
    required this.teacherName,
    required this.weeklyFrequency,
    required this.userId,
    required this.createdAt,
  });

  SubjectModel copyWith({
    String? id,
    String? name,
    String? code,
    String? teacherName,
    int? weeklyFrequency,
    String? userId,
    DateTime? createdAt,
  }) {
    return SubjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      teacherName: teacherName ?? this.teacherName,
      weeklyFrequency: weeklyFrequency ?? this.weeklyFrequency,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'code': code,
      'teacherName': teacherName,
      'weeklyFrequency': weeklyFrequency,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SubjectModel.fromMap(String id, Map<String, dynamic> map) {
    return SubjectModel(
      id: id,
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      teacherName: map['teacherName'] ?? '',
      weeklyFrequency: map['weeklyFrequency'] ?? 3,
      userId: map['userId'] ?? '',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory SubjectModel.fromDocument(DocumentSnapshot doc) {
    return SubjectModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }
}

class SubjectStats {
  final SubjectModel subject;
  final int presentCount;
  final int absentCount;
  final int cancelledCount;

  const SubjectStats({
    required this.subject,
    required this.presentCount,
    required this.absentCount,
    required this.cancelledCount,
  });

  double get attendancePercentage => AttendanceUtils.calculatePercentage(
        present: presentCount,
        absent: absentCount,
      );

  int get totalConducted => presentCount + absentCount;

  String get attendancePctStr =>
      AttendanceUtils.formatPercentage(attendancePercentage);

  String bunkMessage(double target) => AttendanceUtils.getBunkMessage(
        present: presentCount,
        absent: absentCount,
        targetPct: target,
      );

  int? canBunk(double target) => AttendanceUtils.canBunkClasses(
        present: presentCount,
        absent: absentCount,
        targetPct: target,
      );

  int neededToReach(double target) =>
      AttendanceUtils.classesNeededToReachTarget(
        present: presentCount,
        absent: absentCount,
        targetPct: target,
      );
}
