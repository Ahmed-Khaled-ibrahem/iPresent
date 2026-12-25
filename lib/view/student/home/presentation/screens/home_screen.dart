import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/providers/auto_attendance.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/models/session.dart';
import 'package:ipresent/view/student/attendance/presentation/screens/course_detail_screen.dart';
import '../../../../../providers/notifications_provider.dart';
import '../../../../../models/course_model.dart';
import '../../../../teacher/notifications/presentation/screens/notifications_screen.dart';
import '../widgets/ble_scanner_widget.dart';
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: Column(
          children: [
            StudentHeader(
              firstName: profile?.firstName ?? 'Student',
              universityId: profile?.universityId,
              notificationCount: ref.watch(unreadNotificationsCountProvider),
              onNotificationsTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TeacherNotificationsScreen(),
                ),
              ),
              bottom: autoAttendance.when(
                data: (isConnected) => BleScannerWidget(),
                error: (_, _) => const SizedBox(),
                loading: () => const LinearProgressIndicator(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                child: Column(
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
                    if (profile?.levelCode != null)
                      ref
                          .watch(
                            coursesByLevelStreamProvider(profile!.levelCode!),
                          )
                          .when(
                            data: (courses) {
                              final todaySessions = <Map<String, dynamic>>[];
                              for (final course in courses) {
                                for (final session in course.sessions) {
                                  if (DateUtils.isSameDay(
                                    session.startTime,
                                    _selectedDay,
                                  )) {
                                    // Filter by section
                                    final studentSections =
                                        profile.sectionNames;
                                    if (session.section.isEmpty ||
                                        studentSections
                                            .contains(session.section)) {
                                      todaySessions.add({
                                        'course': course,
                                        'session': session,
                                      });
                                    }
                                  }
                                }
                              }
                              return _buildSessions(todaySessions);
                            },
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (e, _) => Text('Error: $e'),
                          )
                    else
                      const Center(child: Text('Level not assigned')),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessions(List<Map<String, dynamic>> sessions) {
    if (sessions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        width: double.infinity,
        decoration: kLCard(radius: 20),
        child: Column(
          children: [
            Icon(
              Icons.event_busy_rounded,
              size: 48,
              color: kLTextHint.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'No classes scheduled\nfor this day',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kLTextSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: sessions.map((data) {
        final Course course = data['course'];
        final Session session = data['session'];
        final timeStr =
            "${DateFormat('h:mm a').format(session.startTime)} - ${DateFormat('h:mm a').format(session.endTime)}";

        return StudentClassCard(
          courseCode: course.courseCode.isEmpty ? course.id : course.courseCode,
          name: course.name,
          time: timeStr,
          session: session,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CourseDetailScreen(course: course),
            ),
          ),
        );
      }).toList(),
    );
  }
}
