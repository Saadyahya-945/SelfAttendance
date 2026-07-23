import 'package:cloud_firestore/cloud_firestore.dart';

class TimetableSlot {
  final String id;
  final String subjectId;
  final String subjectName;
  final String day; // Monday, Tuesday, etc.
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final String room;
  final String userId;

  const TimetableSlot({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.day,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.room,
    required this.userId,
  });

  String get startTime {
    final h = startHour % 12 == 0 ? 12 : startHour % 12;
    final m = startMinute.toString().padLeft(2, '0');
    final period = startHour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  String get endTime {
    final h = endHour % 12 == 0 ? 12 : endHour % 12;
    final m = endMinute.toString().padLeft(2, '0');
    final period = endHour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  String get timeRange => '$startTime – $endTime';

  Map<String, dynamic> toMap() {
    return {
      'subjectId': subjectId,
      'subjectName': subjectName,
      'day': day,
      'startHour': startHour,
      'startMinute': startMinute,
      'endHour': endHour,
      'endMinute': endMinute,
      'room': room,
      'userId': userId,
    };
  }

  factory TimetableSlot.fromMap(String id, Map<String, dynamic> map) {
    return TimetableSlot(
      id: id,
      subjectId: map['subjectId'] ?? '',
      subjectName: map['subjectName'] ?? '',
      day: map['day'] ?? 'Monday',
      startHour: map['startHour'] ?? 9,
      startMinute: map['startMinute'] ?? 0,
      endHour: map['endHour'] ?? 10,
      endMinute: map['endMinute'] ?? 0,
      room: map['room'] ?? '',
      userId: map['userId'] ?? '',
    );
  }

  factory TimetableSlot.fromDocument(DocumentSnapshot doc) {
    return TimetableSlot.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }
}
