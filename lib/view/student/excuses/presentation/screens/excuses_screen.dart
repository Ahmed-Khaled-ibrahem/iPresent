import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ipresent/models/attendance_model.dart';
import 'package:ipresent/models/course_model.dart';
import 'package:ipresent/models/session.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/providers/profile.dart';
import '../../../../../core/theme/light_theme.dart';
import '../../../widgets/student_widgets.dart';
import '../widgets/excuses_widgets.dart';

class ExcusesScreen extends StatefulWidget {
  const ExcusesScreen({super.key});

  @override
  State<ExcusesScreen> createState() => _ExcusesScreenState();
}

class _ExcusesScreenState extends State<ExcusesScreen>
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: Column(
          children: [
            ExcusesHeader(tabController: _tabController),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                physics: const BouncingScrollPhysics(),
                children: [_AbsentClassesTab(), _SubmittedTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AbsentClassesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final levelCode = profile?.levelCode ?? '';

    final coursesAsync = ref.watch(coursesByLevelStreamProvider(levelCode));

    return coursesAsync.when(
      data: (courses) {
        final studentSections = profile?.sectionNames ?? [];
        final List<Map<String, dynamic>> absentSessions = [];

        for (final course in courses) {
          final filteredSessions = course.sessions.where(
            (s) => s.section.isEmpty || studentSections.contains(s.section),
          );
          for (final session in filteredSessions) {
            if (session.endTime.isBefore(DateTime.now())) {
              final records = session.attendance.where(
                (a) => a.userId == profile?.id,
              );
              final attendanceRecord = records.isEmpty ? null : records.first;

              // If no record, or if absent and missing excuse
              if (attendanceRecord == null ||
                  (attendanceRecord.status == AttendanceStatus.absent &&
                      attendanceRecord.excuseStatus == ExcuseStatus.missing)) {
                absentSessions.add({'course': course, 'session': session});
              }
            }
          }
        }

        if (absentSessions.isEmpty) {
          return const Center(
            child: Text(
              'No absent classes without excuses',
              style: TextStyle(
                color: kLTextSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }

        absentSessions.sort((a, b) {
          final s1 = a['session'] as Session;
          final s2 = b['session'] as Session;
          return s2.startTime.compareTo(s1.startTime);
        });

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
          physics: const BouncingScrollPhysics(),
          itemCount: absentSessions.length,
          itemBuilder: (_, i) {
            final course = absentSessions[i]['course'] as Course;
            final session = absentSessions[i]['session'] as Session;

            return StudentExcuseCard(
              courseCode: course.courseCode,
              courseName: course.name,
              date: '',
              time:
                  "${DateFormat('h:mm a').format(session.startTime)} - ${DateFormat('h:mm a').format(session.endTime)}",
              section: session.section,
              status: StudentBadgeStatus.missing,
              actionLabel: 'Submit Excuse',
              onAction: () {
                _showSubmitDialog(
                  context,
                  ref,
                  course,
                  session,
                  profile?.id ?? '',
                );
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  void _showSubmitDialog(
    BuildContext context,
    WidgetRef ref,
    Course course,
    Session session,
    String userId,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          SubmitExcuseDialog(course: course, session: session, userId: userId),
    );
  }
}

class _SubmittedTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final levelCode = profile?.levelCode ?? '';

    final coursesAsync = ref.watch(coursesByLevelStreamProvider(levelCode));

    return coursesAsync.when(
      data: (courses) {
        final studentSections = profile?.sectionNames ?? [];
        final List<Map<String, dynamic>> submittedExcuses = [];

        for (final course in courses) {
          final filteredSessions = course.sessions.where(
            (s) => s.section.isEmpty || studentSections.contains(s.section),
          );
          for (final session in filteredSessions) {
            final records = session.attendance.where(
              (a) => a.userId == profile?.id,
            );
            final attendanceRecord = records.isEmpty ? null : records.first;

            if (attendanceRecord != null &&
                attendanceRecord.excuseStatus != ExcuseStatus.missing) {
              submittedExcuses.add({
                'course': course,
                'session': session,
                'record': attendanceRecord,
              });
            }
          }
        }

        if (submittedExcuses.isEmpty) {
          return const Center(
            child: Text(
              'No submitted excuses',
              style: TextStyle(
                color: kLTextSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }

        submittedExcuses.sort((a, b) {
          final r1 = a['record'] as AttendanceModel;
          final r2 = b['record'] as AttendanceModel;
          return r2.attendanceTime.compareTo(r1.attendanceTime);
        });

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
          physics: const BouncingScrollPhysics(),
          itemCount: submittedExcuses.length,
          itemBuilder: (_, i) {
            final course = submittedExcuses[i]['course'] as Course;
            final session = submittedExcuses[i]['session'] as Session;
            final record = submittedExcuses[i]['record'] as AttendanceModel;

            StudentBadgeStatus badgeStatus;
            switch (record.excuseStatus) {
              case ExcuseStatus.approved:
                badgeStatus = StudentBadgeStatus.approved;
                break;
              case ExcuseStatus.rejected:
                badgeStatus = StudentBadgeStatus.declined;
                break;
              case ExcuseStatus.underReview:
              case ExcuseStatus.missing:
                badgeStatus = StudentBadgeStatus.underReview;
                break;
            }

            return StudentExcuseCard(
              courseCode: course.courseCode,
              courseName: course.name,
              date: DateFormat('MMM d, yyyy').format(session.startTime),
              time:
                  "${DateFormat('h:mm a').format(session.startTime)} - ${DateFormat('h:mm a').format(session.endTime)}",
              section: session.section,
              status: badgeStatus,
              instructorComment: null,
              // Usually retrieved if teacher commented, backend doesn't support instructor comment model currently
              actionLabel: record.excuseType == ExcuseType.file
                  ? 'View File'
                  : 'View Text',
              onAction: () {
                _viewExcuseDetails(context, record);
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  void _viewExcuseDetails(BuildContext context, AttendanceModel record) async {
    if (record.excuseType == ExcuseType.file) {
      final url = record.excuseText; // In file type, text stores the url
      if (url != null && await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open file URL')),
          );
        }
      }
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Excuse Text'),
          content: Text(record.excuseText ?? 'No text provided'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }
}

class SubmitExcuseDialog extends ConsumerStatefulWidget {
  final Course course;
  final Session session;
  final String userId;

  const SubmitExcuseDialog({
    super.key,
    required this.course,
    required this.session,
    required this.userId,
  });

  @override
  ConsumerState<SubmitExcuseDialog> createState() => _SubmitExcuseDialogState();
}

class _SubmitExcuseDialogState extends ConsumerState<SubmitExcuseDialog> {
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _selectedFilePath;
  final _textController = TextEditingController();
  ExcuseType _excuseType = ExcuseType.text; // Start with text

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    final path = file?.path;
    if (path != null && mounted) {
      setState(() {
        _selectedFilePath = path;
        _excuseType = ExcuseType.file;
      });
    }
  }

  Future<void> _submit() async {
    if (_excuseType == ExcuseType.text && _textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your excuse reason.')),
      );
      return;
    }
    if (_excuseType == ExcuseType.file && _selectedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a PDF file.')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      String excuseContent = '';

      if (_excuseType == ExcuseType.file) {
        final file = File(_selectedFilePath!);
        final storageRef = FirebaseStorage.instance.ref().child(
          'excuses/${widget.userId}/${widget.course.id}_${widget.session.id}.pdf',
        );

        final uploadTask = storageRef.putFile(file);

        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          if (snapshot.totalBytes > 0) {
            setState(() {
              _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
            });
          }
        });

        await uploadTask;
        excuseContent = await storageRef.getDownloadURL();
      } else {
        excuseContent = _textController.text.trim();
      }

      await ref
          .read(coursesRepositoryProvider)
          .submitExcuse(
            courseId: widget.course.id,
            sessionId: widget.session.id,
            userId: widget.userId,
            excuseText: excuseContent,
            excuseType: _excuseType,
          );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Excuse submitted successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to submit excuse: $e')));
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFC),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF4C5BD4).withValues(alpha: 0.12),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4C5BD4).withValues(alpha: 0.10),
              blurRadius: 40,
              spreadRadius: -4,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 24,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header ──────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 20),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: const Color(0xFF4C5BD4).withValues(alpha: 0.08),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4C5BD4).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.edit_note_rounded,
                        color: Color(0xFF4C5BD4),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Submit Excuse',
                      style: TextStyle(
                        color: Color(0xFF1A1D2E),
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                    if (!_isUploading)
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFFB0B3C6),
                          size: 20,
                        ),
                        visualDensity: VisualDensity.compact,
                        splashRadius: 18,
                      ),
                  ],
                ),
              ),

              // ── Body ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(24),
                child: _isUploading
                    ? _buildUploadingState()
                    : _buildFormState(),
              ),

              // ── Actions ─────────────────────────────────────────────
              if (!_isUploading)
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF8A8EA8),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: Color(0xFFE2E4F0)),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF4C5BD4), Color(0xFF6B7AE8)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF4C5BD4,
                                ).withValues(alpha: 0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Submit Excuse',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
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

  // ── Upload Progress State ──────────────────────────────────────────
  Widget _buildUploadingState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: CircularProgressIndicator(
                value: _uploadProgress.isFinite ? _uploadProgress : 0.0,
                strokeWidth: 5,
                backgroundColor: const Color(0xFFE8EAF6),
                valueColor: const AlwaysStoppedAnimation(Color(0xFF4C5BD4)),
              ),
            ),
            Text(
              '${((_uploadProgress.isFinite ? _uploadProgress : 0.0) * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                color: Color(0xFF1A1D2E),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Uploading your excuse...',
          style: TextStyle(
            color: Color(0xFF6B6F8A),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _uploadProgress.isFinite ? _uploadProgress : 0.0,
            minHeight: 6,
            backgroundColor: const Color(0xFFE8EAF6),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF4C5BD4)),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // ── Form State ────────────────────────────────────────────────────
  Widget _buildFormState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Type selector
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF0F1F8),
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              _typeTab(
                label: 'Text Reason',
                icon: Icons.notes_rounded,
                value: ExcuseType.text,
              ),
              _typeTab(
                label: 'PDF File',
                icon: Icons.picture_as_pdf_rounded,
                value: ExcuseType.file,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, anim) =>
              FadeTransition(opacity: anim, child: child),
          child: _excuseType == ExcuseType.text
              ? _buildTextField()
              : _buildFileField(),
        ),
      ],
    );
  }

  Widget _typeTab({
    required String label,
    required IconData icon,
    required ExcuseType value,
  }) {
    final isSelected = _excuseType == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _excuseType = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected
                    ? const Color(0xFF4C5BD4)
                    : const Color(0xFFB0B3C6),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? const Color(0xFF4C5BD4)
                      : const Color(0xFFB0B3C6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField() {
    return TextField(
      key: const ValueKey('text'),
      controller: _textController,
      maxLines: 5,
      style: const TextStyle(
        color: Color(0xFF1A1D2E),
        fontSize: 14,
        height: 1.6,
      ),
      decoration: InputDecoration(
        hintText: 'Describe your reason for absence...',
        hintStyle: const TextStyle(color: Color(0xFFB0B3C6), fontSize: 14),
        filled: true,
        fillColor: const Color(0xFFF6F7FC),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E4F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E4F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF4C5BD4), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildFileField() {
    final hasFile = _selectedFilePath != null;
    final fileName = hasFile ? _selectedFilePath!.split('/').last : null;

    return GestureDetector(
      key: const ValueKey('file'),
      onTap: _pickFile,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: hasFile
              ? const Color(0xFF4C5BD4).withValues(alpha: 0.05)
              : const Color(0xFFF6F7FC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasFile
                ? const Color(0xFF4C5BD4).withValues(alpha: 0.35)
                : const Color(0xFFE2E4F0),
            width: hasFile ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              hasFile
                  ? Icons.picture_as_pdf_rounded
                  : Icons.cloud_upload_outlined,
              color: hasFile
                  ? const Color(0xFF4C5BD4)
                  : const Color(0xFFB0B3C6),
              size: 32,
            ),
            const SizedBox(height: 10),
            Text(
              hasFile ? fileName! : 'Tap to select a PDF',
              style: TextStyle(
                color: hasFile
                    ? const Color(0xFF1A1D2E)
                    : const Color(0xFFB0B3C6),
                fontSize: 13,
                fontWeight: hasFile ? FontWeight.w500 : FontWeight.w400,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (hasFile) ...[
              const SizedBox(height: 6),
              const Text(
                'Tap to change file',
                style: TextStyle(color: Color(0xFFB0B3C6), fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
