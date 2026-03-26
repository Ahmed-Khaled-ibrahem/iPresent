import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/models/course_model.dart';
import 'package:ipresent/models/session.dart';
import 'package:ipresent/models/attendance_model.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/providers/users_provider.dart';
import 'package:ipresent/models/profile.dart';
import 'package:ipresent/view/student/widgets/student_widgets.dart';

class SessionLiveAttendanceScreen extends ConsumerWidget {
  final String courseId;
  final String sessionId;

  const SessionLiveAttendanceScreen({
    super.key,
    required this.courseId,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseStreamProvider(courseId));

    return Scaffold(
      backgroundColor: kLBg,
      body: courseAsync.when(
        data: (course) {
          if (course == null) {
            return const Center(child: Text('Course not found'));
          }

          final session = course.sessions.firstWhere(
            (s) => s.id == sessionId,
            orElse: () => throw Exception('Session not found'),
          );

          final studentsAsync = ref.watch(studentsByLevelProvider(course.levelCode));

          return Column(
            children: [
              _buildHeader(context, course, session),
              _buildStats(session, studentsAsync),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  children: [
                    Text(
                      'Student List',
                      style: TextStyle(
                        color: kLTextPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.live_tv_rounded, color: kDanger, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Live Tracking',
                      style: TextStyle(
                        color: kDanger,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: studentsAsync.when(
                  data: (students) {
                    if (students.isEmpty) {
                      return const Center(child: Text('No students enrolled'));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      physics: const BouncingScrollPhysics(),
                      itemCount: students.length,
                      itemBuilder: (context, i) {
                        final student = students[i];
                        final attendance = session.attendance.firstWhere(
                          (a) => a.userId == student.id,
                          orElse: () => attendanceBySessionUser(session, student.id),
                        );

                        return _buildStudentCard(student, attendance, session);
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  AttendanceModel attendanceBySessionUser(Session session, String userId) {
    return AttendanceModel(
      id: '',
      userId: userId,
      attendanceTime: DateTime.now(),
      status: ExcuseStatus.missing,
      excuseType: ExcuseType.text,
    );
  }

  Widget _buildHeader(BuildContext context, Course course, Session session) {
    final dateStr = DateFormat('EEEE, MMM d').format(session.startTime);
    final timeStr =
        "${DateFormat('h:mm a').format(session.startTime)} - ${DateFormat('h:mm a').format(session.endTime)}";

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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  _buildSessionBadge(session.status),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                course.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$dateStr • $timeStr',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionBadge(SessionStatus status) {
    Color color;
    switch (status) {
      case SessionStatus.online: color = kSuccess; break;
      case SessionStatus.cancelled: color = kDanger; break;
      case SessionStatus.offline: color = kLTextHint; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            status.name.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(Session session, AsyncValue<List<Profile>> studentsAsync) {
    return studentsAsync.when(
      data: (students) {
        final total = students.length;
        final present = session.attendance.length;
        final absent = total - present;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Row(
            children: [
              _statItem('Present', present, kSuccess),
              const SizedBox(width: 12),
              _statItem('Absent', absent, kDanger),
              const SizedBox(width: 12),
              _statItem('Late', 0, Colors.orange), // Need logic for late
            ],
          ),
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _statItem(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: kLCard(radius: 16),
        child: Column(
          children: [
            Text(
              value.toString(),
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: kLTextSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard(Profile student, AttendanceModel attendance, Session session) {
    bool isPresent = attendance.id.isNotEmpty;
    bool isLate = isPresent &&
        attendance.attendanceTime.isAfter(
          session.startTime.add(const Duration(minutes: 15)),
        );

    StudentBadgeStatus badgeStatus;
    if (!isPresent) {
      badgeStatus = StudentBadgeStatus.absent;
    } else if (isLate) {
      badgeStatus = StudentBadgeStatus.late;
    } else {
      badgeStatus = StudentBadgeStatus.present;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: kLCard(radius: 18),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(color: kLBg, shape: BoxShape.circle),
          child: Center(
            child: Text(
              (student.firstName?[0] ?? '?').toUpperCase(),
              style: const TextStyle(
                color: kPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        title: Text(
          '${student.firstName} ${student.lastName}',
          style: const TextStyle(
            color: kLTextPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          student.universityId ?? 'No ID',
          style: const TextStyle(
            color: kLTextSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: StudentStatusBadge(status: badgeStatus),
      ),
    );
  }
}
