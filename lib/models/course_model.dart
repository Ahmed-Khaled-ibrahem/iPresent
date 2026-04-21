import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ipresent/models/session.dart';

class Course {
  final String id;
  final String name;
  final String courseCode;
  final String levelCode;
  final String? instructorId;
  final List<Session> sessions;

  Course({
    required this.id,
    required this.name,
    required this.courseCode,
    required this.sessions,
    required this.levelCode,
    this.instructorId,
  });

  Map<String, dynamic> toFirebase() {
    return {
      'name': name,
      'courseCode': courseCode,
      'levelCode': levelCode,
      'instructorId': instructorId,
      'sessions': sessions.map((s) => s.toFirebase()).toList(),
    };
  }

  factory Course.fromFirebase(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? <String, dynamic>{};
    return Course(
      id: doc.id,
      name: (map['name'] as String?) ?? '',
      courseCode: (map['courseCode'] as String?) ?? '',
      levelCode: (map['levelCode'] as String?) ?? '',
      instructorId: map['instructorId'] as String?,
      sessions: (map['sessions'] as List?) != null
          ? (map['sessions'] as List)
              .map((s) => Session.fromMap(s as Map<String, dynamic>))
              .toList()
          : [],
    );
  }
}
