import 'package:cloud_firestore/cloud_firestore.dart';

enum ExcuseStatus { missing, underReview, approved, rejected }

enum ExcuseType { text, file }

enum AttendanceStatus { present, absent, late, partial }

class AttendanceModel {
  final String id;
  final String userId;
  final DateTime attendanceTime;
  final AttendanceStatus? status;
  final ExcuseStatus excuseStatus;
  final String? excuseText;
  final ExcuseType excuseType;
  final bool firstHalfAttended;
  final bool secondHalfAttended;

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.attendanceTime,
    this.status,
    required this.excuseStatus,
    this.excuseText,
    required this.excuseType,
    this.firstHalfAttended = false,
    this.secondHalfAttended = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'attendanceTime': Timestamp.fromDate(attendanceTime),
      'status': status?.name,
      'excuseStatus': excuseStatus.name,
      'excuseText': excuseText,
      'excuseType': excuseType.name,
      'firstHalfAttended': firstHalfAttended,
      'secondHalfAttended': secondHalfAttended,
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: (map['id'] as String?) ?? '',
      userId: (map['userId'] as String?) ?? '',
      attendanceTime:
          (map['attendanceTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: AttendanceStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AttendanceStatus.present,
      ),
      excuseStatus: ExcuseStatus.values.firstWhere(
        (e) => e.name == map['excuseStatus'],
        orElse: () => ExcuseStatus.missing,
      ),
      excuseText: map['excuseText'] as String?,
      excuseType: ExcuseType.values.firstWhere(
        (e) => e.name == map['excuseType'],
        orElse: () => ExcuseType.text,
      ),
      firstHalfAttended: map['firstHalfAttended'] as bool? ?? false,
      secondHalfAttended: map['secondHalfAttended'] as bool? ?? false,
    );
  }
}
