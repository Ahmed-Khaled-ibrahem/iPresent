import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/models/attendance_model.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/providers/excuses_provider.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:url_launcher/url_launcher.dart';

class TeacherExcusesScreen extends ConsumerStatefulWidget {
  const TeacherExcusesScreen({super.key});

  @override
  ConsumerState<TeacherExcusesScreen> createState() =>
      _TeacherExcusesScreenState();
}

class _TeacherExcusesScreenState extends ConsumerState<TeacherExcusesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLBg,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const BouncingScrollPhysics(),
              children: const [_PendingExcusesTab(), _PreviousExcusesTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Student Excuses',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Review and manage absence justifications',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 4,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              tabs: const [
                Tab(text: 'Pending'),
                Tab(text: 'Previous'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingExcusesTab extends ConsumerWidget {
  const _PendingExcusesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final pendingExcusesAsync = ref.watch(
      pendingExcusesProvider(profile?.id ?? ''),
    );

    return pendingExcusesAsync.when(
      data: (excuses) {
        if (excuses.isEmpty) {
          return _buildEmptyState('No pending excuses at the moment.');
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
          physics: const BouncingScrollPhysics(),
          itemCount: excuses.length,
          itemBuilder: (context, i) {
            final excuseInfo = excuses[i];
            return _TeacherExcuseCard(info: excuseInfo, isPending: true);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildEmptyState(String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt_rounded,
            size: 64,
            color: kSuccess.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          const Text(
            'All caught up!',
            style: TextStyle(
              color: kLTextPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(color: kLTextSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _PreviousExcusesTab extends ConsumerWidget {
  const _PreviousExcusesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final previousExcusesAsync = ref.watch(
      previousExcusesProvider(profile?.id ?? ''),
    );

    return previousExcusesAsync.when(
      data: (excuses) {
        if (excuses.isEmpty) return _buildEmptyState('No previous excuses.');

        // Sort by attendance time descending
        final sortedExcuses = [...excuses]
          ..sort(
            (a, b) => b.attendance.attendanceTime.compareTo(
              a.attendance.attendanceTime,
            ),
          );

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
          physics: const BouncingScrollPhysics(),
          itemCount: sortedExcuses.length,
          itemBuilder: (context, i) {
            final excuseInfo = sortedExcuses[i];
            return _TeacherExcuseCard(info: excuseInfo, isPending: false);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildEmptyState(String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_rounded,
            size: 64,
            color: kPrimary.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          const Text(
            'No History',
            style: TextStyle(
              color: kLTextPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(color: kLTextSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _TeacherExcuseCard extends ConsumerWidget {
  final ExcuseInfo info;
  final bool isPending;

  const _TeacherExcuseCard({required this.info, required this.isPending});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = info.course.sessions[info.sessionIndex];
    final dateStr = DateFormat('MMM d, yyyy').format(session.startTime);
    final statusColor = info.attendance.excuseStatus == ExcuseStatus.approved
        ? kSuccess
        : kDanger;
    final statusText = info.attendance.excuseStatus == ExcuseStatus.approved
        ? 'Approved'
        : 'Declined';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: kLCard(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            leading: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: kLBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person_rounded, color: kPrimary),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${info.student.firstName} ${info.student.lastName}',
                    style: const TextStyle(
                      color: kLTextPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: _buildInfoBadge(
                      Icons.badge_outlined,
                      info.student.universityId ?? 'No ID',
                      Colors.blue,
                      padding: 4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildInfoBadge(
                      Icons.book_outlined,
                      info.course.courseCode,
                      kPrimary,
                      padding: 4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (session.section.isNotEmpty)
                    Expanded(
                      child: _buildInfoBadge(
                        Icons.groups_outlined,
                        session.section,
                        kPrimary,
                        padding: 4,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 30),
            child: Divider(
              color: kLTextSecondary.withValues(alpha: 0.3),
              thickness: 1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 12,
                    ),
                    child: _buildInfoBadge(
                      Icons.event_outlined,
                      'Date: $dateStr',
                      kPrimary,
                      padding: 12,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: _buildInfoBadge(
                      Icons.access_time_rounded,
                      '${DateFormat('h:mm a').format(session.startTime)} - ${DateFormat('h:mm a').format(session.endTime)}',
                      Colors.orange,
                      padding: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kLBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kLBorder.withValues(alpha: 0.5)),
              ),
              child: info.attendance.excuseType == ExcuseType.file
                  ? InkWell(
                      onTap: () async {
                        final url = info.attendance.excuseText;
                        if (url != null && await canLaunchUrl(Uri.parse(url))) {
                          await launchUrl(Uri.parse(url));
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Could not open file URL'),
                              ),
                            );
                          }
                        }
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.picture_as_pdf_rounded,
                              color: kDanger,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'View Attached PDF Document',
                                style: TextStyle(
                                  color: kPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.open_in_new_rounded,
                              size: 18,
                              color: kLTextSecondary.withValues(alpha: 0.5),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Text(
                      info.attendance.excuseText ?? 'No text provided.',
                      style: const TextStyle(
                        color: kLTextPrimary,
                        fontSize: 14,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ),
          ),
          if (isPending)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          _handleExcuse(ref, info, ExcuseStatus.rejected),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kDanger,
                        side: const BorderSide(color: kDanger),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Decline',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          _handleExcuse(ref, info, ExcuseStatus.approved),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kSuccess,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Accept',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleExcuse(
    WidgetRef ref,
    ExcuseInfo info,
    ExcuseStatus status,
  ) async {
    final repo = ref.read(coursesRepositoryProvider);
    await repo.updateAttendanceStatus(
      courseId: info.course.id,
      sessionId: info.course.sessions[info.sessionIndex].id,
      userId: info.student.id,
      status: status,
    );
  }

  Widget _buildInfoBadge(IconData icon, String label, Color color, {double? padding}) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: padding ?? 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
