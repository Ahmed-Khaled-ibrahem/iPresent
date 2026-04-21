import 'attendance_model.dart';

enum SessionStatus { offline, online, cancelled }

enum RecordMethod { auto, manual }

class Session {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final SessionStatus status;
  final String code;
  final List<AttendanceModel> attendance;
  final RecordMethod recordMethod;
  final double splitPercentage;
  final String section;
  final String room;

  Session({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.code,
    required this.attendance,
    required this.recordMethod,
    this.splitPercentage = 50.0,
    this.section = '',
    this.room = 'Ipresent-R1',
  });

  Map<String, dynamic> toFirebase() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'status': status.name,
      'code': code,
      'attendance': attendance.map((a) => a.toMap()).toList(),
      'recordMethod': recordMethod.name,
      'splitPercentage': splitPercentage,
      'section': section,
      'room': room,
    };
  }

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: (map['id'] as String?) ?? '',
      startTime: map['startTime'] != null
          ? DateTime.parse(map['startTime'] as String)
          : DateTime.now(),
      endTime: map['endTime'] != null
          ? DateTime.parse(map['endTime'] as String)
          : DateTime.now(),
      status: SessionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => SessionStatus.offline,
      ),
      code: (map['code'] as String?) ?? '',
      attendance: (map['attendance'] as List?) != null
          ? (map['attendance'] as List)
                .map((a) => AttendanceModel.fromMap(a as Map<String, dynamic>))
                .toList()
          : [],
      recordMethod: RecordMethod.values.firstWhere(
        (e) => e.name == map['recordMethod'],
        orElse: () => RecordMethod.auto,
      ),
      splitPercentage: (map['splitPercentage'] as num?)?.toDouble() ?? 50.0,
      section: (map['section'] as String?) ?? '',
      room: (map['room'] as String?) ?? 'Ipresent-R1',
    );
  }
}
