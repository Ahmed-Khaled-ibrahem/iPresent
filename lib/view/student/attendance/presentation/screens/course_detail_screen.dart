import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/models/course_model.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:ipresent/view/student/widgets/student_widgets.dart';
import '../../../../../models/session.dart';
import '../widgets/attendance_widgets.dart';

class CourseDetailScreen extends ConsumerWidget {
  const CourseDetailScreen({super.key, required this.course});

  final Course course;

  StudentBadgeStatus _sessionStatusMapping(SessionStatus s, bool isPresent) {
    if (s == SessionStatus.cancelled) return StudentBadgeStatus.absent; // Can change based on requirement
    return isPresent ? StudentBadgeStatus.present : StudentBadgeStatus.absent;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: Column(
          children: [
            _buildAppBar(context),
            AbsenceProgressCard(
              courseCode: course.id,
              absenceHours: 8,
              maxHours: 8,
            ),
            Expanded(
              child: course.sessions.isEmpty
                  ? const Center(
                      child: Text(
                        'No sessions recorded.',
                        style: TextStyle(
                          color: kLTextSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                      physics: const BouncingScrollPhysics(),
                      itemCount: course.sessions.length,
                      itemBuilder: (context, i) {
                        final session = course.sessions[i];
                        final isPresent = session.attendance.any((a) => a.userId == profile?.id);
                        final dateStr = DateFormat('MMM d, yyyy').format(session.startTime);
                        final timeStr = DateFormat('h:mm a').format(session.startTime);

                        return StudentSessionRow(
                          date: dateStr,
                          time: timeStr,
                          status: _sessionStatusMapping(session.status, isPresent),
                          hasExcuse: false,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: kHeaderGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Text(
                  course.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 48), // Spacer for balance
            ],
          ),
        ),
      ),
    );
  }
}
