
enum SessionStatus { present, absent, late }

enum ExcuseStatus { missing, underReview, approved, rejected }

class CourseModel {
  const CourseModel({
    required this.code,
    required this.name,
    required this.section,
    required this.absenceHours,
    required this.maxAbsenceHours,
    required this.sessions,
  });

  final String code;
  final String name;
  final String section;
  final int absenceHours;
  final int maxAbsenceHours;
  final List<SessionModel> sessions;
}

class SessionModel {
  const SessionModel({
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.hasExcuse = false,
  });

  final String date;
  final String startTime;
  final String endTime;
  final SessionStatus status;
  final bool hasExcuse;

  String get timeRange => '$startTime – $endTime';
}

class ExcuseModel {
  const ExcuseModel({
    required this.courseCode,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.instructorComment,
    this.fileUrl,
  });

  final String courseCode;
  final String date;
  final String startTime;
  final String endTime;
  final ExcuseStatus status;
  final String? instructorComment;
  final String? fileUrl;

  String get timeRange => '$startTime – $endTime';
}

class ClassScheduleModel {
  const ClassScheduleModel({
    required this.courseCode,
    required this.startTime,
    required this.endTime,
    required this.section,
    required this.room,
    this.isCanceled = false,
    this.isOnline = false,
  });

  final String courseCode;
  final String startTime;
  final String endTime;
  final String section;
  final String room;
  final bool isCanceled;
  final bool isOnline;

  String get timeRange => '$startTime – $endTime';
}

class NotificationModel {
  const NotificationModel({
    required this.message,
    required this.time,
    required this.isRead,
  });

  final String message;
  final String time;
  final bool isRead;
}


