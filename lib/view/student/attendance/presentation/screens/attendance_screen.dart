import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:ipresent/providers/university_provider.dart';
import '../../../../../models/course_model.dart';
import '../../../../../providers/rtdb_providers.dart';
import '../widgets/attendance_widgets.dart';
import 'course_detail_screen.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final universities = ref.watch(universitiesProvider);
    final allClassesData = ref.watch(allCoursesProvider);

    for (final c in allClassesData) {
      print(c.name);
      print(c.id);
      print(c.classes);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: Column(
          children: [
            universities.when(
              data: (data) {
                final info = getLevelInfo(profile?.levelCode ?? '', data);
                return AttendanceHeader(
                  level: info['level'] ?? 'N/A',
                  term: info['programme'] ?? 'N/A',
                );
              },
              loading: () => const AttendanceHeader(level: '...', term: '...'),
              error: (_, __) =>
                  const AttendanceHeader(level: 'Error', term: 'Error'),
            ),
            Expanded(
              child: universities.when(
                data: (d) {
                  List<String>? ids = getCoursesIdsByLevelCode(
                    profile?.levelCode ?? '',
                    d,
                  );
                  if (ids == null) {
                    return const Center(child: Text('No Courses Found'));
                  }

                  print("###");
                  print(ids);

                  List<Course> classes = allClassesData
                      .where((c) => ids.contains(c.id))
                      .toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 16),
                        child: Text(
                          'Enrolled Courses',
                          style: TextStyle(
                            color: kLTextPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      ...classes.map((course) {
                        return AttendanceCourseCard(
                          code: course.id,
                          name: course.name,
                          absenceHours: 4,
                          maxHours: course.classes.length,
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
                      }),
                    ],
                  );
                },
                error: (e, s) {
                  return Center(child: Text('Error'));
                },
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String>? getCoursesIdsByLevelCode(String code, universities) {
    if (code.isEmpty) return null;
    final parts = code.split('/');
    if (parts.length != 3) return [];
    final uniCode = parts[0];
    final progCode = parts[1];
    final levelCode = parts[2];

    for (final u in universities) {
      if (u.code == uniCode) {
        for (final p in u.programmes) {
          if (p.code == progCode) {
            for (final l in p.levels) {
              if (l.code == levelCode) {
                return l.courseIds;
              }
            }
          }
        }
      }
    }
    return null;
  }
}
