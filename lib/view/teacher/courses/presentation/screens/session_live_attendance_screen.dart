import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/models/course_model.dart';
import 'package:ipresent/models/notification_model.dart';
import 'package:ipresent/models/session.dart';
import 'package:ipresent/models/attendance_model.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/providers/users_provider.dart';
import 'package:ipresent/models/profile.dart';
import '../../../../../providers/notifications_provider.dart';
import '../../import_attendance_from_csv/import_from_csv.dart';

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

          final studentsAsync = ref.watch(
            studentsByLevelProvider(course.levelCode),
          );

          return Column(
            children: [
              _buildHeader(context, course, session, ref),
              _buildSplitSlider(context, ref, course, session),
              _buildStats(session, studentsAsync),
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 12, 12, 12),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextButton(
                  onPressed: () async {
                    final allStudents =
                        ref
                            .read(studentsByLevelProvider(course.levelCode))
                            .value ??
                        [];
                        
                    final students = session.section.isNotEmpty
                        ? allStudents.where((s) => s.sectionNames.contains(session.section)).toList()
                        : allStudents;

                    if (students.isEmpty) return;

                    final Map<String, AttendanceStatus> updates = {
                      for (var s in students) s.id: AttendanceStatus.present,
                    };

                    await ref
                        .read(coursesRepositoryProvider)
                        .bulkUpdateAttendance(
                          courseId: courseId,
                          sessionId: sessionId,
                          updates: updates,
                        );

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('All students marked as present'),
                          backgroundColor: kSuccess,
                        ),
                      );
                    }
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: kSuccess,
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.done_all_rounded, size: 20),
                      SizedBox(width: 6),
                      Text(
                        'Mark All As Present',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: studentsAsync.when(
                  data: (allStudents) {
                    final students = session.section.isNotEmpty
                        ? allStudents.where((s) => s.sectionNames.contains(session.section)).toList()
                        : allStudents;

                    if (students.isEmpty) {
                      return const Center(child: Text('No students enrolled'));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      physics: const BouncingScrollPhysics(),
                      itemCount: students.length,
                      itemBuilder: (context, i) {
                        final student = students[i];
                        final attendance = session.attendance.firstWhere(
                          (a) => a.userId == student.id,
                          orElse: () =>
                              attendanceBySessionUser(session, student.id),
                        );

                        return _buildStudentCard(
                          context,
                          ref,
                          courseId,
                          session,
                          student,
                          attendance,
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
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
      excuseStatus: ExcuseStatus.missing,
      excuseType: ExcuseType.text,
    );
  }

  Widget _buildHeader(
    BuildContext context,
    Course course,
    Session session,
    WidgetRef ref,
  ) {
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
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  if (session.recordMethod == RecordMethod.manual) ...[
                    TextButton(
                      onPressed: () async {
                        final result = await pickAndParseMeetingCSV();
                        print("###");
                        print(result);
                        if (result != null) {
                          final totalDuration = result.meetingDurationSeconds;
                          final attendanceMap = result.attendanceMap;

                          final Map<String, AttendanceStatus> updates = {};
                          final List<String> importedNames = [];

                          // Get students to find names
                          final students =
                              ref
                                  .read(
                                    studentsByLevelProvider(course.levelCode),
                                  )
                                  .value ??
                              [];

                          for (var entry in attendanceMap.entries) {
                            final userId = entry.key;
                            final seconds = entry.value;

                            // Status logic based on duration:
                            // > 80% Present
                            // > 50% Partial
                            // > 0% Late
                            AttendanceStatus status;
                            if (totalDuration == 0) {
                              status = AttendanceStatus.present;
                            } else if (seconds >= totalDuration * 0.8) {
                              status = AttendanceStatus.present;
                            } else if (seconds >= totalDuration * 0.5) {
                              status = AttendanceStatus.partial;
                            } else {
                              status = AttendanceStatus.late;
                            }

                            updates[userId] = status;

                            final student = students.firstWhere(
                              (s) => s.id == userId,
                              orElse: () => Profile(
                                id: userId,
                                role: UserRole.student,
                                email: '',
                                createdAt: DateTime.now(),
                                updatedAt: DateTime.now(),
                              ),
                            );

                            if (student.firstName != null) {
                              importedNames.add(
                                '${student.firstName} ${student.lastName}',
                              );
                            } else {
                              importedNames.add(userId);
                            }
                          }

                          if (updates.isNotEmpty) {
                            await ref
                                .read(coursesRepositoryProvider)
                                .bulkUpdateAttendance(
                                  courseId: courseId,
                                  sessionId: sessionId,
                                  updates: updates,
                                );

                            if (context.mounted) {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  title: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: kSuccess,
                                        size: 28,
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        'Import Success',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 20,
                                          color: kLTextPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Successfully imported attendance for ${importedNames.length} students from the CSV file.',
                                        style: const TextStyle(
                                          color: kLTextSecondary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      const Text(
                                        'Imported Students:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: kLTextPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        height: 200,
                                        width: double.maxFinite,
                                        decoration: BoxDecoration(
                                          color: kLBg,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.withOpacity(0.1),
                                          ),
                                        ),
                                        child: ListView.separated(
                                          padding: const EdgeInsets.all(12),
                                          shrinkWrap: true,
                                          itemCount: importedNames.length,
                                          separatorBuilder: (context, index) =>
                                              const Divider(
                                                height: 1,
                                                indent: 32,
                                              ),
                                          itemBuilder: (context, index) {
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 10,
                                                  ),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(6),
                                                    decoration:
                                                        const BoxDecoration(
                                                          color: Colors.white,
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                    child: const Icon(
                                                      Icons.person_rounded,
                                                      size: 14,
                                                      color: kPrimary,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Text(
                                                      importedNames[index],
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 14,
                                                        color: kLTextPrimary,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: ElevatedButton(
                                        onPressed: () => Navigator.pop(context),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: kPrimary,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                          elevation: 0,
                                        ),
                                        child: const Text(
                                          'Done',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                          }
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: kPrimary,
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.upload_file_rounded, size: 20),
                          SizedBox(width: 6),
                          Text(
                            'Import',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Consumer(
                    builder: (context, ref, child) {
                      return _buildRecordMethodSwitch(
                        context,
                        ref,
                        courseId,
                        session,
                      );
                    },
                  ),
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

  Widget _buildRecordMethodSwitch(
    BuildContext context,
    WidgetRef ref,
    String courseId,
    Session session,
  ) {
    final isAuto = session.recordMethod == RecordMethod.auto;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isAuto ? 'Auto' : 'Manual',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 24,
            width: 40,
            child: Switch(
              value: isAuto,
              onChanged: (value) async {
                final newMethod = value
                    ? RecordMethod.auto
                    : RecordMethod.manual;
                await ref
                    .read(coursesRepositoryProvider)
                    .updateSessionRecordMethod(
                      courseId: courseId,
                      sessionId: session.id,
                      recordMethod: newMethod,
                    );

                final notifCtrl = ref.read(notificationsRepositoryProvider);
                final user = FirebaseAuth.instance.currentUser;
                await notifCtrl.addNotification(
                  NotificationModel(
                    id: 'd',
                    userId: user!.uid,
                    title: 'Record method changed',
                    message:
                        'Successfully changed to ${newMethod.name.toUpperCase()}',
                    time: DateTime.now(),
                    isRead: false,
                  ),
                );
              },
              activeThumbColor: Colors.white,
              activeTrackColor: kSuccess,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: Colors.white.withOpacity(0.3),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(Session session, AsyncValue<List<Profile>> studentsAsync) {
    return studentsAsync.when(
      data: (allStudents) {
        final students = session.section.isNotEmpty
            ? allStudents.where((s) => s.sectionNames.contains(session.section)).toList()
            : allStudents;
        final total = students.length;

        int present = 0;
        int partial = 0;
        int late = 0;

        for (final attendance in session.attendance) {
          final status = attendance.status;
          if (status == AttendanceStatus.present) {
            present++;
          } else if (status == AttendanceStatus.partial) {
            partial++;
          } else if (status == AttendanceStatus.late) {
            late++;
          }
        }

        final absent = total - present - partial - late;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          child: Row(
            children: [
              _statItem('Present', present, kSuccess),
              const SizedBox(width: 8),
              _statItem('Partial', partial, Colors.blue),
              const SizedBox(width: 8),
              _statItem('Absent', absent.clamp(0, total), kDanger),
              const SizedBox(width: 8),
              _statItem('Late', late, Colors.orange),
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

  Widget _buildStudentCard(
    BuildContext context,
    WidgetRef ref,
    String courseId,
    Session session,
    Profile student,
    AttendanceModel attendance,
  ) {
    final isAuto = session.recordMethod != RecordMethod.auto;
    final currentStatus = attendance.status ?? AttendanceStatus.absent;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: kLCard(radius: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: kLBg,
                shape: BoxShape.circle,
              ),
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
            trailing: _buildStatusBadge(currentStatus),
          ),
          if (isAuto)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  _buildStatusButton(
                    context,
                    ref,
                    courseId,
                    session.id,
                    student.id,
                    AttendanceStatus.present,
                    currentStatus,
                    'Present',
                    kSuccess,
                  ),
                  const SizedBox(width: 8),
                  _buildStatusButton(
                    context,
                    ref,
                    courseId,
                    session.id,
                    student.id,
                    AttendanceStatus.absent,
                    currentStatus,
                    'Absent',
                    kDanger,
                  ),
                  const SizedBox(width: 8),
                  _buildStatusButton(
                    context,
                    ref,
                    courseId,
                    session.id,
                    student.id,
                    AttendanceStatus.partial,
                    currentStatus,
                    'Partial',
                    Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _buildStatusButton(
                    context,
                    ref,
                    courseId,
                    session.id,
                    student.id,
                    AttendanceStatus.late,
                    currentStatus,
                    'Late',
                    Colors.orange,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(AttendanceStatus status) {
    Color color;
    String label;
    switch (status) {
      case AttendanceStatus.present:
        color = kSuccess;
        label = 'Present';
        break;
      case AttendanceStatus.partial:
        color = Colors.blue;
        label = 'Partial';
        break;
      case AttendanceStatus.absent:
        color = kDanger;
        label = 'Absent';
        break;
      case AttendanceStatus.late:
        color = Colors.orange;
        label = 'Late';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildStatusButton(
    BuildContext context,
    WidgetRef ref,
    String courseId,
    String sessionId,
    String userId,
    AttendanceStatus status,
    AttendanceStatus currentStatus,
    String label,
    Color color,
  ) {
    final isSelected = currentStatus == status;

    return Expanded(
      child: GestureDetector(
        onTap: () async {
          if (!isSelected) {
            await ref
                .read(coursesRepositoryProvider)
                .updateStudentAttendanceStatus(
                  courseId: courseId,
                  sessionId: sessionId,
                  userId: userId,
                  status: status,
                );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade400,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSplitSlider(
    BuildContext context,
    WidgetRef ref,
    Course course,
    Session session,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Attendance Split (1st / 2nd half)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: kLTextPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              Text(
                '${session.splitPercentage.toInt()}% / ${100 - session.splitPercentage.toInt()}%',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kLTextSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          Slider(
            value: session.splitPercentage,
            min: 10,
            max: 90,
            divisions: 16,
            activeColor: kPrimary,
            inactiveColor: kPrimary.withOpacity(0.2),
            onChanged: (val) {},
            onChangeEnd: (val) {
              ref
                  .read(coursesRepositoryProvider)
                  .updateSessionSplitPercentage(
                    courseId: course.id,
                    sessionId: session.id,
                    splitPercentage: val,
                  );
            },
          ),
        ],
      ),
    );
  }
}
