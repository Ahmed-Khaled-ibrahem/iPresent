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

final pendingExcusesProvider = Provider.family<AsyncValue<List<ExcuseInfo>>, String>((ref, instructorId) {
  final coursesAsync = ref.watch(instructorCoursesProvider(instructorId));
  final allUsersAsync = ref.watch(allUsersStreamProvider);

  if (coursesAsync.isLoading || allUsersAsync.isLoading) {
    return const AsyncValue.loading();
  }

  if (coursesAsync.hasError) {
    return AsyncValue.error(coursesAsync.error!, coursesAsync.stackTrace!);
  }
  if (allUsersAsync.hasError) {
    return AsyncValue.error(allUsersAsync.error!, allUsersAsync.stackTrace!);
  }

  final courses = coursesAsync.value ?? [];
  final users = allUsersAsync.value ?? [];

  final allExcuses = <ExcuseInfo>[];
  for (final course in courses) {
    for (int i = 0; i < course.sessions.length; i++) {
      final session = course.sessions[i];
      for (final attendance in session.attendance) {
        if (attendance.excuseStatus == ExcuseStatus.underReview) {
          final student = users.firstWhere(
            (s) => s.id == attendance.userId,
            orElse: () => Profile(
              id: attendance.userId,
              role: UserRole.student,
              email: '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              firstName: 'Unknown',
              lastName: 'Student'
            ),
          );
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

  return AsyncValue.data(allExcuses);
});

final previousExcusesProvider = Provider.family<AsyncValue<List<ExcuseInfo>>, String>((ref, instructorId) {
  final coursesAsync = ref.watch(instructorCoursesProvider(instructorId));
  final allUsersAsync = ref.watch(allUsersStreamProvider);

  if (coursesAsync.isLoading || allUsersAsync.isLoading) {
    return const AsyncValue.loading();
  }

  if (coursesAsync.hasError) {
    return AsyncValue.error(coursesAsync.error!, coursesAsync.stackTrace!);
  }
  if (allUsersAsync.hasError) {
    return AsyncValue.error(allUsersAsync.error!, allUsersAsync.stackTrace!);
  }

  final courses = coursesAsync.value ?? [];
  final users = allUsersAsync.value ?? [];

  final allExcuses = <ExcuseInfo>[];
  for (final course in courses) {
    for (int i = 0; i < course.sessions.length; i++) {
      final session = course.sessions[i];
      for (final attendance in session.attendance) {
        if (attendance.excuseStatus == ExcuseStatus.approved || attendance.excuseStatus == ExcuseStatus.rejected) {
          final student = users.firstWhere(
            (s) => s.id == attendance.userId,
            orElse: () => Profile(
              id: attendance.userId,
              role: UserRole.student,
              email: '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              firstName: 'Unknown',
              lastName: 'Student'
            ),
          );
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

  return AsyncValue.data(allExcuses);
});
