import 'package:firebase_auth/firebase_auth.dart';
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

import '../../../../../models/notification_model.dart';
import '../../../../../providers/groups_provider.dart';
import '../../../../../providers/notifications_provider.dart';

class CourseManagementScreen extends ConsumerWidget {
  final Course course;

  const CourseManagementScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch for real-time updates of the course data (sessions)
    final courseAsync = ref.watch(courseStreamProvider(course.id));

    return Scaffold(
      backgroundColor: kLBg,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: courseAsync.when(
              data: (updatedCourse) {
                final sessions = updatedCourse?.sessions ?? [];
                if (sessions.isEmpty) {
                  return _buildEmptyState();
                }
                // Sort sessions by date (descending)
                final sortedSessions = List<Session>.from(sessions)
                  ..sort((a, b) => b.startTime.compareTo(a.startTime));

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  physics: const BouncingScrollPhysics(),
                  itemCount: sortedSessions.length,
                  itemBuilder: (context, index) {
                    final session = sortedSessions[index];
                    return SessionCard(
                      course: updatedCourse!,
                      session: session,
                      onDelete: () =>
                          _confirmDelete(context, ref, updatedCourse, session),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSessionDialog(
          context,
          ref,
          courseAsync.asData?.value ?? course,
        ),
        label: const Text(
          'Add Session',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        icon: const Icon(Icons.add_rounded),
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: kHeaderGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Consumer(
                      builder: (context, ref, child) {
                        final groupAsync = ref.watch(
                          groupStreamProvider(course.levelCode),
                        );
                        return Text(
                          '${groupAsync.value?.programme} \n${groupAsync.value?.level} \n${groupAsync.value?.name}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy_rounded,
            size: 64,
            color: kLTextHint.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          const Text(
            'No sessions scheduled',
            style: TextStyle(
              color: kLTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the "+" button below to add your first session.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kLTextSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  void _showAddSessionDialog(
    BuildContext context,
    WidgetRef ref,
    Course currentCourse,
  ) {
    showDialog(
      context: context,
      builder: (_) => AddSessionDialog(
        onAdd: (startTime, endTime) {
          final newSession = Session(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            startTime: startTime,
            endTime: endTime,
            status: SessionStatus.offline,
            code: 'N/A',
            attendance: [],
            recordMethod: RecordMethod.auto,
          );

          final updatedSessions = List<Session>.from(currentCourse.sessions)
            ..add(newSession);
          final updatedCourse = Course(
            id: currentCourse.id,
            name: currentCourse.name,
            levelCode: currentCourse.levelCode,
            instructorId: currentCourse.instructorId,
            sessions: updatedSessions,
          );

          ref
              .read(coursesRepositoryProvider)
              .updateCourse(course: updatedCourse);
        },
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Course currentCourse,
    Session session,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kLSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Delete Session',
          style: TextStyle(color: kLTextPrimary, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Are you sure you want to remove this session? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: kLTextSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          LGradientButton(
            label: 'Delete',
            width: 100,
            height: 40,
            onTap: () {
              final updatedSessions = List<Session>.from(currentCourse.sessions)
                ..removeWhere((s) => s.id == session.id);

              final updatedCourse = Course(
                id: currentCourse.id,
                name: currentCourse.name,
                levelCode: currentCourse.levelCode,
                instructorId: currentCourse.instructorId,
                sessions: updatedSessions,
              );

              ref
                  .read(coursesRepositoryProvider)
                  .updateCourse(course: updatedCourse);
              Navigator.pop(context);
            },
            overrideColor: kDanger,
          ),
        ],
      ),
    );
  }
}

class SessionCard extends ConsumerWidget {
  final Course course;
  final Session session;
  final VoidCallback onDelete;

  const SessionCard({
    super.key,
    required this.course,
    required this.session,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateStr = DateFormat('EEEE, MMM d').format(session.startTime);
    final timeStr =
        "${DateFormat('h:mm a').format(session.startTime)} - ${DateFormat('h:mm a').format(session.endTime)}";

    final studentsAsync = ref.watch(studentsByLevelProvider(course.levelCode));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: kLCard(radius: 18),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: kPrimaryGlow,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_available_rounded,
                color: kPrimary,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateStr,
                    style: const TextStyle(
                      color: kLTextPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    timeStr,
                    style: const TextStyle(
                      color: kLTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              _buildStatusBadge(session.status),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showStatusPicker(context, ref),
                icon: const Icon(Icons.edit_note_rounded, size: 16),
                label: const Text('Status', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: kPrimary,
                ),
              ),
            ],
          ),
        ),
        trailing: IconButton(
          onPressed: onDelete,
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: kDanger,
            size: 20,
          ),
          tooltip: 'Remove Session',
        ),
        children: [
          const Divider(height: 1),
          studentsAsync.when(
            data: (students) {
              if (students.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No students enrolled in this level',
                    style: TextStyle(color: kLTextSecondary, fontSize: 12),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: students.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: kLBorder.withOpacity(0.3)),
                itemBuilder: (context, i) {
                  final student = students[i];
                  final attendance = session.attendance.firstWhere(
                    (a) => a.userId == student.id,
                    orElse: () => AttendanceModel(
                      id: '',
                      userId: student.id,
                      attendanceTime: DateTime.now(),
                      excuseStatus: ExcuseStatus.missing,
                      excuseType: ExcuseType.text,
                    ),
                  );

                  return _buildStudentRow(student, attendance);
                },
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Error loading students: $e',
                style: const TextStyle(color: kDanger, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(SessionStatus status) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case SessionStatus.online:
        color = kSuccess;
        label = 'ONLINE';
        icon = Icons.wifi_rounded;
        break;
      case SessionStatus.offline:
        color = kLTextSecondary;
        label = 'On Campus';
        icon = Icons.place_outlined;
        break;
      case SessionStatus.cancelled:
        color = kDanger;
        label = 'CANCELLED';
        icon = Icons.block_flipped;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentRow(Profile student, AttendanceModel attendance) {
    // Logic for attendance status
    bool isPresent = attendance.id.isNotEmpty;
    bool isLate =
        isPresent &&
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: kLBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                (student.firstName?[0] ?? '?').toUpperCase(),
                style: const TextStyle(
                  color: kPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${student.firstName} ${student.lastName}',
                  style: const TextStyle(
                    color: kLTextPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  student.universityId ?? 'No ID',
                  style: const TextStyle(
                    color: kLTextSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          StudentStatusBadge(status: badgeStatus),
        ],
      ),
    );
  }

  void _showStatusPicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: kLSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Change Session Status',
              style: TextStyle(
                color: kLTextPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            _statusOption(context, ref, SessionStatus.offline),
            _statusOption(context, ref, SessionStatus.online),
            _statusOption(context, ref, SessionStatus.cancelled),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _statusOption(
    BuildContext context,
    WidgetRef ref,
    SessionStatus status,
  ) {
    final isSelected = session.status == status;
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case SessionStatus.online:
        color = kSuccess;
        label = 'Online Session';
        icon = Icons.wifi_rounded;
        break;
      case SessionStatus.offline:
        color = kLTextSecondary;
        label = 'On Campus';
        icon = Icons.place_rounded;
        break;
      case SessionStatus.cancelled:
        color = kDanger;
        label = 'Cancel Session';
        icon = Icons.block_flipped;
        break;
    }

    return ListTile(
      onTap: () {
        _updateSessionStatus(ref, status);
        Navigator.pop(context);
      },
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? kPrimary : kLTextPrimary,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: kPrimary)
          : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  void _updateSessionStatus(WidgetRef ref, SessionStatus newStatus) async {
    final updatedSessions = List<Session>.from(course.sessions);
    final index = updatedSessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      updatedSessions[index] = Session(
        id: session.id,
        startTime: session.startTime,
        endTime: session.endTime,
        status: newStatus,
        code: session.code,
        attendance: session.attendance,
        recordMethod: session.recordMethod,
      );

      final updatedCourse = Course(
        id: course.id,
        name: course.name,
        levelCode: course.levelCode,
        instructorId: course.instructorId,
        sessions: updatedSessions,
      );

      ref.read(coursesRepositoryProvider).updateCourse(course: updatedCourse);

      final notifCtrl = ref.read(notificationsRepositoryProvider);
      final user = FirebaseAuth.instance.currentUser;
      await notifCtrl.addNotification(
        NotificationModel(
          id: 'd',
          userId: user!.uid,
          title:
              'Session on ${DateFormat('EEEE, MMM d').format(session.startTime)}',
          message: 'Status changed to ${newStatus.name.toUpperCase()}',
          time: DateTime.now(),
          isRead: false,
        ),
      );
    }
  }
}

class AddSessionDialog extends StatefulWidget {
  final Function(DateTime startTime, DateTime endTime) onAdd;

  const AddSessionDialog({super.key, required this.onAdd});

  @override
  State<AddSessionDialog> createState() => _AddSessionDialogState();
}

class _AddSessionDialogState extends State<AddSessionDialog> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kLSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: const Text(
        'New Session',
        style: TextStyle(color: kLTextPrimary, fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPickerRow(
              icon: Icons.calendar_today_rounded,
              label: 'Date',
              value: DateFormat('MMM d, yyyy').format(_selectedDate),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            _buildPickerRow(
              icon: Icons.login_rounded,
              label: 'Start Time',
              value: _startTime.format(context),
              onTap: () => _pickTime(true),
            ),
            const SizedBox(height: 16),
            _buildPickerRow(
              icon: Icons.logout_rounded,
              label: 'End Time',
              value: _endTime.format(context),
              onTap: () => _pickTime(false),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: kLTextSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Consumer(
          builder: (context, ref, child) {
            return LGradientButton(
              label: 'Create',
              width: 120,
              height: 44,
              onTap: () async {
                final start = DateTime(
                  _selectedDate.year,
                  _selectedDate.month,
                  _selectedDate.day,
                  _startTime.hour,
                  _startTime.minute,
                );
                final end = DateTime(
                  _selectedDate.year,
                  _selectedDate.month,
                  _selectedDate.day,
                  _endTime.hour,
                  _endTime.minute,
                );

                if (end.isBefore(start)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('End time must be after start time'),
                    ),
                  );
                  return;
                }

                widget.onAdd(start, end);
                Navigator.pop(context);

                final notifCtrl = ref.read(notificationsRepositoryProvider);
                final user = FirebaseAuth.instance.currentUser;
                await notifCtrl.addNotification(
                  NotificationModel(
                    id: 'd',
                    userId: user!.uid,
                    title: 'New Session',
                    message:
                        'A new session has been added on ${DateFormat('EEEE, MMM d').format(start)}',
                    time: DateTime.now(),
                    isRead: false,
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildPickerRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: kLBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLBorder.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: kPrimary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: kLTextSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: kLTextPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: kLTextHint,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final time = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (time != null) {
      setState(() {
        if (isStart) {
          _startTime = time;
        } else {
          _endTime = time;
        }
      });
    }
  }
}
