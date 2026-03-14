import 'package:flutter/material.dart';
import '../../../../../../../models/models.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../widgets/shared_widgets.dart';

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key, required this.course});

  final CourseModel course;

  BadgeStatus _sessionBadge(SessionStatus s) {
    switch (s) {
      case SessionStatus.present:
        return BadgeStatus.present;
      case SessionStatus.absent:
        return BadgeStatus.absent;
      case SessionStatus.late:
        return BadgeStatus.late;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: Container(
              color: AppColors.surface,
              child: course.sessions.isEmpty
                  ? const Center(
                      child: Text(
                        'No sessions recorded.',
                        style: TextStyle(color: AppColors.textHint),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: course.sessions.length,
                      itemBuilder: (context, i) {
                        final s = course.sessions[i];
                        return SessionRow(
                          date: s.date,
                          time: s.timeRange,
                          status: _sessionBadge(s.status),
                          hasExcuse: s.hasExcuse,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      course.code,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            AbsenceProgressHeader(
              courseCode: course.code,
              absenceHours: course.absenceHours,
              maxHours: course.maxAbsenceHours,
            ),
          ],
        ),
      ),
    );
  }
}
