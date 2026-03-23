enum ExcuseStatus { missing, underReview, approved, rejected }

enum ExcuseType { text, file }

class AttendanceModel {
  final String id;
  final String userId;
  final DateTime attendanceTime;
  final ExcuseStatus status;
  final String? excuseText;
  final ExcuseType excuseType;

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.attendanceTime,
    required this.status,
    this.excuseText,
    required this.excuseType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'attendanceTime': attendanceTime.toIso8601String(),
      'status': status.name,
      'excuseText': excuseText,
      'excuseType': excuseType.name,
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: (map['id'] as String?) ?? '',
      userId: (map['userId'] as String?) ?? '',
      attendanceTime: map['attendanceTime'] != null
          ? DateTime.parse(map['attendanceTime'] as String)
          : DateTime.now(),
      status: ExcuseStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ExcuseStatus.missing,
      ),
      excuseText: map['excuseText'] as String?,
      excuseType: ExcuseType.values.firstWhere(
        (e) => e.name == map['excuseType'],
        orElse: () => ExcuseType.text,
      ),
    );
  }
}
