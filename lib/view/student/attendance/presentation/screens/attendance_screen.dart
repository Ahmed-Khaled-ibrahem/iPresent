import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:ipresent/providers/courses_provider.dart';
import '../../../../../models/attendance_model.dart';
import '../widgets/attendance_widgets.dart';
import 'course_detail_screen.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final levelCode = profile?.levelCode ?? '';

    final coursesAsync = ref.watch(coursesByLevelStreamProvider(levelCode));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: Column(
          children: [
            const AttendanceHeader(
              level: 'Enrolled Courses',
              term: 'Current Semester',
            ),
            Expanded(
              child: coursesAsync.when(
                data: (courses) {
                  if (courses.isEmpty) {
                    return const Center(
                      child: Text(
                        'No Courses Found',
                        style: TextStyle(
                          color: kLTextSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
                    physics: const BouncingScrollPhysics(),
                    itemCount: courses.length,
                    itemBuilder: (context, index) {
                      final course = courses[index];

                      int absenceHours = 0;
                      for (final session in course.sessions) {
                        if (session.endTime.isBefore(DateTime.now())) {
                          final records = session.attendance.where(
                            (a) => a.userId == profile?.id,
                          );
                          final attendanceRecord = records.isEmpty
                              ? null
                              : records.first;

                          if (attendanceRecord == null ||
                              attendanceRecord.status ==
                                  AttendanceStatus.absent) {
                            absenceHours++;
                          }
                        }
                      }

                      return AttendanceCourseCard(
                        code: course.id.substring(0, 5),
                        name: course.name,
                        courseCode: course.courseCode,
                        absenceHours: absenceHours,
                        sessionsLength: course.sessions.length,
                        maxHours: 10,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CourseDetailScreen(course: course),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text(
                    'Error: $error',
                    style: const TextStyle(color: kDanger),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
