import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/models/course_model.dart';
import 'package:ipresent/view/student/widgets/student_widgets.dart';
import '../../../../../models/session.dart';
import '../widgets/attendance_widgets.dart';

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key, required this.course});

  final Course course;

  StudentBadgeStatus _sessionStatus(SessionStatus s) {
    switch (s) {
      case SessionStatus.cancelled:
        return StudentBadgeStatus.present;
      case SessionStatus.offline:
        return StudentBadgeStatus.absent;
      case SessionStatus.online:
        return StudentBadgeStatus.late;
    }
  }

  @override
  Widget build(BuildContext context) {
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
            // Expanded(
            //   child: course.classes.isEmpty
            //       ? const Center(
            //           child: Text(
            //             'No sessions recorded.',
            //             style: TextStyle(
            //               color: kLTextSecondary,
            //               fontWeight: FontWeight.w600,
            //             ),
            //           ),
            //         )
            //       : ListView.builder(
            //           padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
            //           physics: const BouncingScrollPhysics(),
            //           itemCount: course.classes.length,
            //           itemBuilder: (context, i) {
            //             final s = course.classes[i];
            //             // return StudentSessionRow(
            //             //   date: s.date,
            //             //   time: s.timeRange,
            //             //   status: _sessionStatus(s.status),
            //             //   hasExcuse: s.hasExcuse,
            //             // );
            //           },
            //         ),
            // ),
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
