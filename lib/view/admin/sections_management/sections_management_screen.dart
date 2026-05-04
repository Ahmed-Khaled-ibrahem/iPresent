import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/core/widgets/widgets.dart';
import 'package:ipresent/models/course_model.dart';
import 'package:ipresent/models/session.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/models/profile.dart';
import 'package:ipresent/providers/users_provider.dart';

class SectionsManagementScreen extends ConsumerWidget {
  const SectionsManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(coursesStreamProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: kLBg,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              backgroundColor: kLSurface,
              expandedHeight: 105,
              pinned: true,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                centerTitle: false,
                titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
                title: Row(
                  children: [
                    const SizedBox(width: 30),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: kPrimaryContainer(radius: 9),
                      child: const Icon(
                        Icons.collections_bookmark_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Sections Management',
                        style: TextStyle(
                          color: kLTextPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: coursesAsync.when(
                data: (courses) => SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final course = courses[index];
                    return _CourseSectionCard(course: course);
                  }, childCount: courses.length),
                ),
                loading: () => const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) =>
                    SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showManageStudents(context),
          backgroundColor: kPrimary,
          icon: const Icon(Icons.people_alt_rounded, color: Colors.white),
          label: const Text(
            'Manage Student Sections',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  void _showManageStudents(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _ManageStudentSectionsSheet(),
    );
  }
}

class _CourseSectionCard extends ConsumerWidget {
  final Course course;

  const _CourseSectionCard({required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: kLCard(),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: kPrimary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.book_rounded, color: kPrimary, size: 20),
        ),
        title: Text(
          course.name,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: kLTextPrimary,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          '${course.sessions.length} Sessions',
          style: const TextStyle(
            color: kLTextSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                ...course.sessions.map(
                  (session) =>
                      _SessionListTile(course: course, session: session),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _addSession(context, ref),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Session'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addSession(BuildContext context, WidgetRef ref) async {
    final newSession = Session(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: DateTime.now(),
      endTime: DateTime.now().add(const Duration(hours: 2)),
      status: SessionStatus.offline,
      code: '',
      attendance: [],
      recordMethod: RecordMethod.auto,
      section: '',
    );

    final result = await showDialog<Session>(
      context: context,
      builder: (context) => _EditSessionDialog(session: newSession),
    );

    if (result != null) {
      await ref.read(coursesRepositoryProvider).addSession(course.id, result);
    }
  }
}

class _SessionListTile extends ConsumerWidget {
  final Course course;
  final Session session;

  const _SessionListTile({required this.course, required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      decoration: BoxDecoration(
        color: kLBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kLBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // show the date
                Row(
                  children: [
                    const Icon(
                      Icons.date_range,
                      size: 14,
                      color: kLTextSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('yyyy-MM-dd').format(session.startTime),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                        color: kLTextPrimary,
                      ),
                    ),
                  ],
                ),
                /////
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: kLTextSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${DateFormat('h:mm a').format(session.startTime)} - ${DateFormat('h:mm a').format(session.endTime)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: kLTextPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: kPrimary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          session.section.isEmpty
                              ? 'No Section'
                              : session.section,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: kPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: kLTextSecondary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.meeting_room_rounded,
                                size: 10, color: kLTextSecondary),
                            const SizedBox(width: 4),
                            Text(
                              session.room,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: kLTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('EEEE').format(session.startTime),
                        style: const TextStyle(
                          fontSize: 11,
                          color: kLTextSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _editSession(context, ref),
            icon: const Icon(Icons.edit_rounded, size: 20, color: kPrimary),
          ),
          IconButton(
            onPressed: () => _deleteSession(context, ref),
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: kDanger,
            ),
          ),
        ],
      ),
    );
  }

  void _editSession(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<Session>(
      context: context,
      builder: (context) => _EditSessionDialog(session: session),
    );

    if (result != null) {
      await ref
          .read(coursesRepositoryProvider)
          .updateSession(course.id, result);
    }
  }

  void _deleteSession(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Session'),
        content: const Text('Are you sure you want to delete this session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: kDanger)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref
          .read(coursesRepositoryProvider)
          .deleteSession(course.id, session.id);
    }
  }
}

class _EditSessionDialog extends StatefulWidget {
  final Session session;

  const _EditSessionDialog({required this.session});

  @override
  State<_EditSessionDialog> createState() => _EditSessionDialogState();
}

class _EditSessionDialogState extends State<_EditSessionDialog> {
  late DateTime startTime;
  late DateTime endTime;
  late TextEditingController _sectionCtrl;
  late SessionStatus status;
  late String room;

  @override
  void initState() {
    super.initState();
    startTime = widget.session.startTime;
    endTime = widget.session.endTime;
    _sectionCtrl = TextEditingController(text: widget.session.section);
    status = widget.session.status;
    room = widget.session.room;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.session.id.isEmpty ? 'Add Session' : 'Edit Session'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Start Time'),
              subtitle: Text(DateFormat('yyyy-MM-dd HH:mm').format(startTime)),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: startTime,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(startTime),
                  );
                  if (time != null) {
                    setState(() {
                      startTime = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      );
                    });
                  }
                }
              },
            ),
            ListTile(
              title: const Text('End Time'),
              subtitle: Text(DateFormat('yyyy-MM-dd HH:mm').format(endTime)),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: endTime,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(endTime),
                  );
                  if (time != null) {
                    setState(() {
                      endTime = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      );
                    });
                  }
                }
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Section (e.g. 7w2)',
              controller: _sectionCtrl,
              prefixIcon: Icons.grid_view_rounded,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: room,
              decoration: const InputDecoration(
                labelText: 'Room',
                prefixIcon: Icon(Icons.meeting_room_rounded),
              ),
              items: const [
                DropdownMenuItem(value: 'Ipresent-R1', child: Text('Ipresent-R1')),
                DropdownMenuItem(value: 'Ipresent-R2', child: Text('Ipresent-R2')),
              ],
              onChanged: (v) => setState(() => room = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<SessionStatus>(
              value: status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: SessionStatus.values
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(e.name.toUpperCase()),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => status = v!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(
              context,
              Session(
                id: widget.session.id,
                startTime: startTime,
                endTime: endTime,
                status: status,
                code: widget.session.code,
                attendance: widget.session.attendance,
                recordMethod: widget.session.recordMethod,
                splitPercentage: widget.session.splitPercentage,
                section: _sectionCtrl.text.trim(),
                room: room,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ManageStudentSectionsSheet extends ConsumerStatefulWidget {
  const _ManageStudentSectionsSheet();

  @override
  ConsumerState<_ManageStudentSectionsSheet> createState() =>
      _ManageStudentSectionsSheetState();
}

class _ManageStudentSectionsSheetState
    extends ConsumerState<_ManageStudentSectionsSheet> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersStreamProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: kLSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: kLBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const Icon(Icons.people_alt_rounded, color: kPrimary),
                  const SizedBox(width: 12),
                  const Text(
                    'Manage Student Sections',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: kLTextPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AppTextField(
              label: 'Search students...',
              onChanged: (v) => setState(() => _search = v),
              prefixIcon: Icons.search_rounded,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: usersAsync.when(
              data: (users) {
                final students = users
                    .where((u) => u.role == UserRole.student)
                    .where(
                      (u) =>
                          u.firstName?.toLowerCase().contains(
                            _search.toLowerCase(),
                          ) ??
                          false ||
                              u.lastName!.toLowerCase().contains(
                                _search.toLowerCase(),
                              ) ??
                          false ||
                              u.email.toLowerCase().contains(
                                _search.toLowerCase(),
                              ),
                    )
                    .toList();

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return _StudentSectionTile(student: student);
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
}

class _StudentSectionTile extends ConsumerWidget {
  final Profile student;

  const _StudentSectionTile({required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kLBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kLBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: kPrimary.withOpacity(0.1),
            child: Text(
              (student.firstName != null && student.firstName!.isNotEmpty)
                  ? student.firstName![0].toUpperCase()
                  : 'S',
              style: const TextStyle(
                color: kPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${student.firstName ?? ''} ${student.lastName ?? ''}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: kLTextPrimary,
                  ),
                ),
                Text(
                  student.email,
                  style: const TextStyle(fontSize: 12, color: kLTextSecondary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    ...student.sectionNames.map(
                      (s) => Chip(
                        label: Text(s, style: const TextStyle(fontSize: 10)),
                        onDeleted: () => _removeSection(ref, s),
                        deleteIconColor: kDanger,
                        backgroundColor: kPrimary.withOpacity(0.05),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    ActionChip(
                      label: const Icon(Icons.add_rounded, size: 14),
                      onPressed: () => _addSection(context, ref),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addSection(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Section for Student'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Section name (e.g. 7w2)',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final updated = Profile(
        id: student.id,
        role: student.role,
        email: student.email,
        firstName: student.firstName,
        lastName: student.lastName,
        profilePictureUrl: student.profilePictureUrl,
        universityId: student.universityId,
        createdAt: student.createdAt,
        updatedAt: student.updatedAt,
        phoneId: student.phoneId,
        phoneModel: student.phoneModel,
        lastTimeReLinked: student.lastTimeReLinked,
        levelCode: student.levelCode,
        fcmToken: student.fcmToken,
        sectionNames: [...student.sectionNames, result],
      );
      await ref.read(usersRepositoryProvider).updateProfile(updated);
    }
  }

  void _removeSection(WidgetRef ref, String section) async {
    final updated = Profile(
      id: student.id,
      role: student.role,
      email: student.email,
      firstName: student.firstName,
      lastName: student.lastName,
      profilePictureUrl: student.profilePictureUrl,
      universityId: student.universityId,
      createdAt: student.createdAt,
      updatedAt: student.updatedAt,
      phoneId: student.phoneId,
      phoneModel: student.phoneModel,
      lastTimeReLinked: student.lastTimeReLinked,
      levelCode: student.levelCode,
      fcmToken: student.fcmToken,
      sectionNames: student.sectionNames.where((s) => s != section).toList(),
    );
    await ref.read(usersRepositoryProvider).updateProfile(updated);
  }
}
