import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/models/attendance_model.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/providers/excuses_provider.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:url_launcher/url_launcher.dart';

class TeacherExcusesScreen extends ConsumerWidget {
  const TeacherExcusesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final pendingExcusesAsync = ref.watch(
      pendingExcusesProvider(profile?.id ?? ''),
    );

    return Scaffold(
      backgroundColor: kLBg,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: pendingExcusesAsync.when(
              data: (excuses) {
                if (excuses.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                  physics: const BouncingScrollPhysics(),
                  itemCount: excuses.length,
                  itemBuilder: (context, i) {
                    final excuseInfo = excuses[i];
                    return _buildExcuseCard(context, ref, excuseInfo);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: kHeaderGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Student Excuses',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Review pending absence justifications',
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

  Widget _buildExcuseCard(
    BuildContext context,
    WidgetRef ref,
    ExcuseInfo info,
  ) {
    final session = info.course.sessions[info.sessionIndex];
    final dateStr = DateFormat('MMM d, yyyy').format(session.startTime);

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
            title: Text(
              '${info.student.firstName} ${info.student.lastName}',
              style: const TextStyle(
                color: kLTextPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            subtitle: Text(
              'For ${info.course.name} on $dateStr',
              style: const TextStyle(
                color: kLTextSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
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
                border: Border.all(color: kLBorder.withOpacity(0.5)),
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
                              color: kLTextSecondary.withOpacity(0.5),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt_rounded,
            size: 64,
            color: kSuccess.withOpacity(0.3),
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
          const Text(
            'No pending excuses at the moment.',
            style: TextStyle(color: kLTextSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
