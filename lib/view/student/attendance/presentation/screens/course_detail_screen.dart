import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/models/course_model.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:ipresent/view/student/widgets/student_widgets.dart';
import '../../../../../models/attendance_model.dart';
import '../widgets/attendance_widgets.dart';

class CourseDetailScreen extends ConsumerWidget {
  const CourseDetailScreen({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final studentSections = profile?.sectionNames ?? [];
    final filteredSessions = course.sessions.where((s) {
      return s.section.isEmpty || studentSections.contains(s.section);
    }).toList();

    int absenceHours = 0;
    int maxHours = filteredSessions.isEmpty ? 1 : filteredSessions.length;

    for (final session in filteredSessions) {
      if (session.endTime.isBefore(DateTime.now())) {
        final records = session.attendance.where(
          (a) => a.userId == profile?.id,
        );
        final attendanceRecord = records.isEmpty ? null : records.first;

        if (attendanceRecord == null ||
            attendanceRecord.status == AttendanceStatus.absent) {
          absenceHours++;
        }
      }
    }

    return Scaffold(
      backgroundColor: kLBg,
      body: Column(
        children: [
          _CourseHeader(
            course: course,
            absenceHours: absenceHours,
            maxHours: maxHours,
          ),
          Expanded(
            child: filteredSessions.isEmpty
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
                    itemCount: filteredSessions.length,
                    itemBuilder: (context, i) {
                      final session = filteredSessions[i];
                      final records = session.attendance.where(
                        (a) => a.userId == profile?.id,
                      );
                      final attendanceRecord = records.isEmpty
                          ? null
                          : records.first;

                      StudentBadgeStatus badgeStatus =
                          StudentBadgeStatus.absent;
                      bool hasExcuse = false;

                      if (attendanceRecord != null) {
                        if (attendanceRecord.status ==
                            AttendanceStatus.present) {
                          badgeStatus = StudentBadgeStatus.present;
                        } else if (attendanceRecord.status ==
                            AttendanceStatus.late) {
                          badgeStatus = StudentBadgeStatus.late;
                        } else if (attendanceRecord.status ==
                            AttendanceStatus.partial) {
                          badgeStatus = StudentBadgeStatus.partial;
                        } else {
                          badgeStatus = StudentBadgeStatus.absent;
                        }
                        hasExcuse =
                            attendanceRecord.excuseStatus !=
                            ExcuseStatus.missing;
                      } else {
                        if (session.endTime.isAfter(DateTime.now())) {
                          badgeStatus = StudentBadgeStatus.absent;
                        } else {
                          badgeStatus = StudentBadgeStatus.absent;
                        }
                      }

                      final dateStr = DateFormat(
                        'MMM d, yyyy',
                      ).format(session.startTime);
                      final timeStr =
                          "${DateFormat('h:mm a').format(session.startTime)} - ${DateFormat('h:mm a').format(session.endTime)}";

                      return StudentSessionRow(
                        date: dateStr,
                        time: timeStr,
                        status: badgeStatus,
                        hasExcuse: hasExcuse,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _CourseHeader extends StatelessWidget {
  final Course course;
  final int absenceHours;
  final int maxHours;

  const _CourseHeader({
    required this.course,
    required this.absenceHours,
    required this.maxHours,
  });

  @override
  Widget build(BuildContext context) {
    const int warn1 = 4;
    const int warn2 = 8;
    const int deprived = 10;

    final progress = (absenceHours / deprived).clamp(0.0, 1.0);

    StudentBadgeStatus headerStatus;
    if (absenceHours >= deprived) {
      headerStatus = StudentBadgeStatus.deprived;
    } else if (absenceHours >= warn2) {
      headerStatus = StudentBadgeStatus.warn2;
    } else if (absenceHours >= warn1) {
      headerStatus = StudentBadgeStatus.warn1;
    } else {
      headerStatus = StudentBadgeStatus.safe;
    }

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: kHeaderGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // App Bar Row
            Padding(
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

            // Progress Section
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$absenceHours / $deprived Hours',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      StudentStatusBadge(status: headerStatus),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Absence Exposure',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Stack(
                    children: [
                      Container(
                        height: 10,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      LayoutBuilder(
                        builder: (context, constraints) => AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          height: 10,
                          width: constraints.maxWidth * progress,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.3),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _GuideChip(
                          icon: Icons.info_outline_rounded,
                          title: '${warn1}h',
                          subtitle: '1st Warning',
                          color: kSuccess,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _GuideChip(
                          icon: Icons.warning_amber_rounded,
                          title: '${warn2}h',
                          subtitle: '2nd Warning',
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _GuideChip(
                          icon: Icons.block_rounded,
                          title: '${deprived}h',
                          subtitle: 'Deprivation',
                          color: kDanger,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideChip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _GuideChip({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: color.withValues(alpha: 0.9),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
