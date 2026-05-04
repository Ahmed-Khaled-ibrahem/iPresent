import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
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

class CourseManagementScreen extends ConsumerStatefulWidget {
  final Course course;

  const CourseManagementScreen({super.key, required this.course});

  @override
  ConsumerState<CourseManagementScreen> createState() =>
      _CourseManagementScreenState();
}

class _CourseManagementScreenState
    extends ConsumerState<CourseManagementScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final courseAsync = ref.watch(courseStreamProvider(widget.course.id));

    return Scaffold(
      backgroundColor: kLBg,
      body: Column(
        children: [
          _buildHeader(context),
          _buildTabBar(),
          Expanded(
            child: courseAsync.when(
              data: (updatedCourse) {
                if (_selectedTab == 0) {
                  return _buildSessionsList(updatedCourse);
                } else {
                  return _buildStudentsList(updatedCourse);
                }
              },
              loading: () => Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      // floatingActionButton: _selectedTab == 0
      //     ? FloatingActionButton.extended(
      //         onPressed: () => _showAddSessionDialog(
      //           context,
      //           ref,
      //           courseAsync.asData?.value ?? widget.course,
      //         ),
      //         label: const Text(
      //           'Add Session',
      //           style: TextStyle(fontWeight: FontWeight.w700),
      //         ),
      //         icon: const Icon(Icons.add_rounded),
      //         backgroundColor: kPrimary,
      //         foregroundColor: Colors.white,
      //       )
      //     : null,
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
                      widget.course.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Row(
                      children: [
                        const SizedBox(width: 4),
                        Consumer(
                          builder: (context, ref, child) {
                            final groupAsync = ref.watch(
                              groupStreamProvider(widget.course.levelCode),
                            );
                            return OutlinedButton(
                              onPressed: null,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                side: BorderSide(
                                  color: Colors.white.withOpacity(0.5),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${groupAsync.value?.level.toString().toUpperCase()}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 4),
                        OutlinedButton(
                          onPressed: null,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            side: BorderSide(
                              color: Colors.white.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            widget.course.courseCode,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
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
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kLSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kLBorder.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = 0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedTab == 0 ? kPrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Sessions',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _selectedTab == 0 ? Colors.white : kLTextSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = 1),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedTab == 1 ? kPrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Students',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _selectedTab == 1 ? Colors.white : kLTextSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionsList(Course? updatedCourse) {
    final sessions = updatedCourse?.sessions ?? [];
    if (sessions.isEmpty) {
      return _buildEmptyState();
    }
    final sortedSessions = List<Session>.from(sessions)
      ..sort((a, b) => b.startTime.compareTo(a.startTime));

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      physics: const BouncingScrollPhysics(),
      itemCount: sortedSessions.length,
      itemBuilder: (context, index) {
        final session = sortedSessions[index];
        return SessionCard(
          course: updatedCourse!,
          session: session,
          onDelete: () => _confirmDelete(context, ref, updatedCourse, session),
        );
      },
    );
  }

  Widget _buildStudentsList(Course? updatedCourse) {
    final studentsAsync = ref.watch(
      studentsByLevelProvider(widget.course.levelCode),
    );
    final sessions = updatedCourse?.sessions ?? [];

    return studentsAsync.when(
      data: (students) {
        if (students.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.people_outline_rounded,
                  size: 64,
                  color: kLTextHint.withOpacity(0.4),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No students enrolled',
                  style: TextStyle(
                    color: kLTextPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            _buildExportButton(context, updatedCourse!, students),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: students.length,
                itemBuilder: (context, index) {
                  final student = students[index];
                  return _buildStudentCard(student, sessions);
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildStudentCard(Profile student, List<Session> sessions) {
    int missedHours = 0;
    for (final session in sessions) {
      final attendance = session.attendance.firstWhere(
        (a) => a.userId == student.id,
        orElse: () => AttendanceModel(
          id: '',
          userId: student.id,
          attendanceTime: DateTime.now(),
          status: AttendanceStatus.absent,
          excuseStatus: ExcuseStatus.missing,
          excuseType: ExcuseType.text,
        ),
      );
      if (attendance.status == AttendanceStatus.absent) {
        final duration = session.endTime.difference(session.startTime);
        missedHours += duration.inHours;
      }
    }

    Color progressColor;
    if (missedHours < 4) {
      progressColor = kSuccess;
    } else if (missedHours < 10) {
      progressColor = Colors.orange;
    } else {
      progressColor = kDanger;
    }

    final maxHours = 20;
    final progress = (missedHours / maxHours).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: kLCard(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${student.firstName} ${student.lastName}',
                      style: const TextStyle(
                        color: kLTextPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      student.universityId ?? 'No ID',
                      style: const TextStyle(
                        color: kLTextSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: kLBorder.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$missedHours hrs',
                style: TextStyle(
                  color: progressColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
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
                courseCode: currentCourse.courseCode,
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

  Widget _buildExportButton(
    BuildContext context,
    Course course,
    List<Profile> students,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: InkWell(
        onTap: () => _exportReport(context, course, students),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: kPrimary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kPrimary.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.file_download_outlined, color: kPrimary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Export Excel Report',
                style: TextStyle(
                  color: kPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportReport(
    BuildContext context,
    Course course,
    List<Profile> students,
  ) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final excel = Excel.createExcel();
      final Sheet sheet = excel['Attendance Report'];

      // Title row
      sheet.merge(
        CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0),
        CellIndex.indexByColumnRow(
          columnIndex: 3 + course.sessions.length,
          rowIndex: 0,
        ),
      );
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
        ..value = TextCellValue('Course: ${course.name}')
        ..cellStyle = CellStyle(
          bold: true,
          fontSize: 14,
          horizontalAlign: HorizontalAlign.Center,
        );

      // Date row
      sheet.merge(
        CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1),
        CellIndex.indexByColumnRow(
          columnIndex: 3 + course.sessions.length,
          rowIndex: 1,
        ),
      );
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1))
        ..value = TextCellValue(
          'Generated: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
        )
        ..cellStyle = CellStyle(
          fontSize: 10,
          horizontalAlign: HorizontalAlign.Center,
        );

      // Empty row
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 2))
          .value = TextCellValue(
        '',
      );

      // Header row
      final headers = ['Student ID', 'First Name', 'Last Name'];
      for (var i = 0; i < headers.length; i++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 3))
          ..value = TextCellValue(headers[i])
          ..cellStyle = CellStyle(
            bold: true,
            backgroundColorHex: ExcelColor.fromHexString('#4472C4'),
            fontColorHex: ExcelColor.white,
            horizontalAlign: HorizontalAlign.Center,
          );
      }

      // Session headers
      final sortedSessions = List<Session>.from(course.sessions)
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

      for (var i = 0; i < sortedSessions.length; i++) {
        final session = sortedSessions[i];
        final dateStr = DateFormat('MM/dd').format(session.startTime);
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3 + i, rowIndex: 3))
          ..value = TextCellValue(dateStr)
          ..cellStyle = CellStyle(
            bold: true,
            backgroundColorHex: ExcelColor.fromHexString('#4472C4'),
            fontColorHex: ExcelColor.white,
            horizontalAlign: HorizontalAlign.Center,
          );
      }

      // Total column
      sheet.cell(
          CellIndex.indexByColumnRow(
            columnIndex: 3 + sortedSessions.length,
            rowIndex: 3,
          ),
        )
        ..value = TextCellValue('Present')
        ..cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.fromHexString('#70AD47'),
          fontColorHex: ExcelColor.white,
          horizontalAlign: HorizontalAlign.Center,
        );

      sheet.cell(
          CellIndex.indexByColumnRow(
            columnIndex: 4 + sortedSessions.length,
            rowIndex: 3,
          ),
        )
        ..value = TextCellValue('Absent')
        ..cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.fromHexString('#C5504B'),
          fontColorHex: ExcelColor.white,
          horizontalAlign: HorizontalAlign.Center,
        );

      // Student data rows
      for (var i = 0; i < students.length; i++) {
        final student = students[i];
        final rowIndex = 4 + i;

        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          student.universityId ?? 'N/A',
        );
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          student.firstName ?? 'N/A',
        );
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          student.lastName ?? 'N/A',
        );

        int presentCount = 0;
        int absentCount = 0;

        for (var j = 0; j < sortedSessions.length; j++) {
          final session = sortedSessions[j];
          final attendance = session.attendance.firstWhere(
            (a) => a.userId == student.id,
            orElse: () => AttendanceModel(
              id: '',
              userId: student.id,
              attendanceTime: DateTime.now(),
              status: AttendanceStatus.absent,
              excuseStatus: ExcuseStatus.missing,
              excuseType: ExcuseType.text,
            ),
          );

          String statusSymbol;
          String colorHex;

          switch (attendance.status) {
            case AttendanceStatus.present:
              statusSymbol = 'P';
              colorHex = '#70AD47';
              presentCount++;
              break;
            case AttendanceStatus.late:
              statusSymbol = 'L';
              colorHex = '#FFC000';
              presentCount++;
              break;
            case AttendanceStatus.absent:
              statusSymbol = 'A';
              colorHex = '#C5504B';
              absentCount++;
              break;
            default:
              statusSymbol = 'A';
              colorHex = '#C5504B';
              absentCount++;
          }

          sheet.cell(
              CellIndex.indexByColumnRow(
                columnIndex: 3 + j,
                rowIndex: rowIndex,
              ),
            )
            ..value = TextCellValue(statusSymbol)
            ..cellStyle = CellStyle(
              horizontalAlign: HorizontalAlign.Center,
              fontColorHex: ExcelColor.fromHexString(colorHex),
              bold: true,
            );
        }

        // Present count
        sheet.cell(
            CellIndex.indexByColumnRow(
              columnIndex: 3 + sortedSessions.length,
              rowIndex: rowIndex,
            ),
          )
          ..value = IntCellValue(presentCount)
          ..cellStyle = CellStyle(
            horizontalAlign: HorizontalAlign.Center,
            fontColorHex: ExcelColor.fromHexString('#70AD47'),
            bold: true,
          );

        // Absent count
        sheet.cell(
            CellIndex.indexByColumnRow(
              columnIndex: 4 + sortedSessions.length,
              rowIndex: rowIndex,
            ),
          )
          ..value = IntCellValue(absentCount)
          ..cellStyle = CellStyle(
            horizontalAlign: HorizontalAlign.Center,
            fontColorHex: ExcelColor.fromHexString('#C5504B'),
            bold: true,
          );
      }

      // Set column widths
      sheet.setColumnWidth(0, 15);
      sheet.setColumnWidth(1, 15);
      sheet.setColumnWidth(2, 15);
      for (var i = 0; i < sortedSessions.length; i++) {
        sheet.setColumnWidth(3 + i, 8);
      }
      sheet.setColumnWidth(3 + sortedSessions.length, 10);
      sheet.setColumnWidth(4 + sortedSessions.length, 10);

      // Save file
      final bytes = excel.save();
      if (bytes == null) throw Exception('Failed to generate Excel file');

      final directory = await getTemporaryDirectory();
      final fileName =
          '${course.name.replaceAll(' ', '_')}_attendance_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.xlsx';
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      if (context.mounted) {
        Navigator.pop(context);
        final box = context.findRenderObject() as RenderBox;
        await Share.shareXFiles(
          [XFile(filePath)],
          subject: 'Attendance Report - ${course.name}',
          text: 'Attendance report for ${course.name}',
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        );
      }
    } catch (e) {
      if (context.mounted) {
        // Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: kDanger,
          ),
        );
      }
    }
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
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatusBadge(session.status),
                if (session.section.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: kPrimary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: kPrimary.withOpacity(0.3)),
                    ),
                    child: Text(
                      'Sec ${session.section}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: kPrimary,
                      ),
                    ),
                  ),
                ],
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
          _buildSessionContent(studentsAsync),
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
    final status = attendance.status ?? AttendanceStatus.absent;

    StudentBadgeStatus badgeStatus;
    switch (status) {
      case AttendanceStatus.present:
        badgeStatus = StudentBadgeStatus.present;
        break;
      case AttendanceStatus.late:
        badgeStatus = StudentBadgeStatus.late;
        break;
      case AttendanceStatus.partial:
        badgeStatus = StudentBadgeStatus.partial;
        break;
      case AttendanceStatus.absent:
        badgeStatus = StudentBadgeStatus.absent;
        break;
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

  Widget _buildSessionContent(AsyncValue<List<Profile>> studentsAsync) {
    final now = DateTime.now();
    final hasStarted = session.startTime.isBefore(now);

    if (!hasStarted) {
      final duration = session.startTime.difference(now);
      final days = duration.inDays;
      final hours = duration.inHours.remainder(24);

      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.timer_outlined,
                color: kPrimary.withOpacity(0.5),
                size: 32,
              ),
              const SizedBox(height: 12),
              Text(
                days > 0
                    ? 'Will start in $days days and $hours hours'
                    : hours > 0
                    ? 'Will start in $hours hours'
                    : 'Will start soon',
                style: const TextStyle(
                  color: kLTextSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return studentsAsync.when(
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
                status: AttendanceStatus.absent,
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
        courseCode: course.courseCode,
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
