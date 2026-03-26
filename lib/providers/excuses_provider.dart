import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/models/attendance_model.dart';
import 'package:ipresent/models/course_model.dart';
import 'package:ipresent/models/profile.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/providers/users_provider.dart';

class ExcuseInfo {
  final Course course;
  final int sessionIndex;
  final AttendanceModel attendance;
  final Profile student;

  ExcuseInfo({
    required this.course,
    required this.sessionIndex,
    required this.attendance,
    required this.student,
  });
}

final pendingExcusesProvider = StreamProvider.family<List<ExcuseInfo>, String>((ref, instructorId) {
  final coursesAsync = ref.watch(instructorCoursesProvider(instructorId));

  return coursesAsync.when(
    data: (courses) {
      if (courses.isEmpty) return Stream.value([]);

      // Combining all possible student flows into one stream
      // This is slightly complex in Riverpod families but we'll manage:
      return Stream.fromFuture(Future.microtask(() async {
        final allExcuses = <ExcuseInfo>[];
        for (final course in courses) {
          final students = await ref.read(studentsByLevelProvider(course.levelCode).future);
          
          for (int i = 0; i < course.sessions.length; i++) {
            final session = course.sessions[i];
            for (final attendance in session.attendance) {
              if (attendance.excuseStatus == ExcuseStatus.underReview) {
                final student = students.firstWhere((s) => s.id == attendance.userId, orElse: () => Profile(
                  id: attendance.userId,
                  role: UserRole.student,
                  email: '',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                  firstName: 'Unknown',
                  lastName: 'Student'
                ));
                allExcuses.add(ExcuseInfo(
                  course: course,
                  sessionIndex: i,
                  attendance: attendance,
                  student: student,
                ));
              }
            }
          }
        }
        return allExcuses;
      }));
    },
    loading: () => const Stream.empty(),
    error: (e, _) => Stream.error(e),
  );
});
