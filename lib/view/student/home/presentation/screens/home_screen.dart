import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/providers/auto_attendance.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:ipresent/view/student/notifications/presentation/screens/notifications_screen.dart';
import '../../../../../providers/university_provider.dart';
import '../../../../../models/course_model.dart';
import '../../../../../providers/rtdb_providers.dart';
import '../widgets/home_widgets.dart';

class StudentHomeScreen extends ConsumerStatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  ConsumerState<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends ConsumerState<StudentHomeScreen> {
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final autoAttendance = ref.watch(autoAttendanceProvider);
    final unis = ref.watch(universitiesProvider.future);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: Column(
          children: [
            StudentHeader(
              firstName: profile?.firstName ?? 'Student',
              universityId: profile?.universityId,
              notificationCount: 0,
              onNotificationsTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
              bottom: autoAttendance.when(
                data: (isConnected) => BleStatusCard(isConnected: isConnected),
                error: (_, __) => const SizedBox(),
                loading: () => const LinearProgressIndicator(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                child: FutureBuilder(
                  future: unis,
                  builder: (context, asyncSnapshot) {
                    final todayClasses = ref.watch(
                      coursesByDayProvider(_selectedDay),
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WeekDatePicker(
                          selectedDay: _selectedDay,
                          onDaySelected: (day) =>
                              setState(() => _selectedDay = day),
                        ),
                        const SizedBox(height: 24),
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 12),
                          child: Text(
                            'Classes Schedule',
                            style: TextStyle(
                              color: kLTextPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        _buildClasses(todayClasses),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClasses(List<Course> courses) {
    if (courses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Text(
            'No classes today',
            style: TextStyle(
              color: kLTextPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
      );
    }
    return Column(
      children: courses.map((course) {
        return StudentClassCard(
          courseCode: course.id,
          onTap: () {},
          name: course.name,
          room: 'room',
          time: course.classes
              .where((c) => c.dateTime.day == _selectedDay.day)
              .first
              .dateTime
              .toString(),
          isCanceled: false,
          isOnline: false,
        );
      }).toList(),
    );
  }

  dynamic getCoursesIdsByLevelCode(String code, universities) {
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
  }
}
