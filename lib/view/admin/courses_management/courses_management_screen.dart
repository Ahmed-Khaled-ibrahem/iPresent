import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/light_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/course_model.dart';
import '../../../providers/courses_provider.dart';
import '../../../models/profile.dart';
import '../../../providers/users_provider.dart';
import '../manage_profiles/widgets/group_selector_bottom_sheet.dart';
import 'widgets/instructor_selector_bottom_sheet.dart';

class CoursesManagementScreen extends ConsumerWidget {
  const CoursesManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(coursesStreamProvider);
    final coursesRepo = ref.read(coursesRepositoryProvider);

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
                        Icons.book_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: const Text(
                        'Courses Management',
                        style: TextStyle(
                          color: kLTextPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: GestureDetector(
                      onTap: () async {
                        await showDialog<bool>(
                          context: context,
                          builder: (_) => _AddEditCourseDialog(
                            repository: coursesRepo,
                            initial: null,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: kPrimaryContainer(radius: 10),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'New',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: coursesAsync.when(
                  data: (courses) {
                    if (courses.isEmpty) {
                      return const _CoursesEmptyState();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${courses.length} course${courses.length != 1 ? 's' : ''} found',
                          style: const TextStyle(
                            color: kLTextSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: courses.length,
                          itemBuilder: (context, index) {
                            final course = courses[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _CourseTile(
                                course: course,
                                onEdit: () async {
                                  await showDialog<bool>(
                                    context: context,
                                    builder: (_) => _AddEditCourseDialog(
                                      repository: coursesRepo,
                                      initial: course,
                                    ),
                                  );
                                },
                                onDelete: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => _ConfirmDeleteCourseDialog(
                                      title: course.name,
                                    ),
                                  );
                                  if (confirmed != true) return;
                                  await coursesRepo.deleteCourse(course.id);
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                  loading: () => const ShimmerSkeleton(
                    height: 92,
                    borderRadius: 16,
                    itemCount: 6,
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      'Error: $e',
                      style: const TextStyle(
                        color: kLTextSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}

class _CoursesEmptyState extends StatelessWidget {
  const _CoursesEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: kLCard(),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('No courses yet'),
          Text(
            'Add your first course in Firestore (`courses`).',
            style: TextStyle(
              color: kLTextSecondary.withValues(alpha: 0.9),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseTile extends StatelessWidget {
  final Course course;
  final Future<void> Function() onEdit;
  final Future<void> Function() onDelete;

  const _CourseTile({
    required this.course,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: kLCard(),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: kPrimaryGradient,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kPrimary.withValues(alpha: 0.25)),
            ),
            child: const Icon(Icons.book_rounded, color: kPrimary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        course.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: kLTextPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (course.courseCode.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: kPrimary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          course.courseCode,
                          style: const TextStyle(
                            color: kPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Level Code: ${course.levelCode}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: kLTextSecondary.withValues(alpha: 0.95),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
                if (course.instructorId != null) ...[
                  const SizedBox(height: 6),
                  _InstructorLabel(instructorId: course.instructorId!),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Edit',
            onPressed: () => onEdit(),
            icon: const Icon(Icons.edit_rounded, color: kPrimary),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => onDelete(),
            icon: const Icon(Icons.delete_outline_rounded, color: kDanger),
          ),
        ],
      ),
    );
  }
}

class _AddEditCourseDialog extends StatefulWidget {
  final CoursesRepository repository;
  final Course? initial;

  const _AddEditCourseDialog({required this.repository, required this.initial});

  @override
  State<_AddEditCourseDialog> createState() => _AddEditCourseDialogState();
}

class _AddEditCourseDialogState extends State<_AddEditCourseDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _courseCodeCtrl;
  late final TextEditingController _levelCodeCtrl;
  String? _instructorId;
  String? _instructorName;

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _nameCtrl = TextEditingController(text: i?.name ?? '');
    _courseCodeCtrl = TextEditingController(text: i?.courseCode ?? '');
    _levelCodeCtrl = TextEditingController(text: i?.levelCode ?? '');
    _instructorId = i?.instructorId;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _courseCodeCtrl.dispose();
    _levelCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      if (widget.initial == null) {
        await widget.repository.createCourse(
          name: _nameCtrl.text.trim(),
          courseCode: _courseCodeCtrl.text.trim(),
          levelCode: _levelCodeCtrl.text.trim(),
          instructorId: _instructorId,
        );
      } else {
        final updated = Course(
          id: widget.initial!.id,
          name: _nameCtrl.text.trim(),
          courseCode: _courseCodeCtrl.text.trim(),
          levelCode: _levelCodeCtrl.text.trim(),
          instructorId: _instructorId,
          sessions: widget.initial!.sessions,
        );
        await widget.repository.updateCourse(course: updated);
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    return AlertDialog(
      backgroundColor: kLSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kPrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isEdit ? Icons.edit_rounded : Icons.add_rounded,
              color: kPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            isEdit ? 'Edit Course' : 'New Course',
            style: const TextStyle(
              color: kLTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader('Course Details'),
                const SizedBox(height: 8),
                Column(
                  children: [
                    AppTextField(
                      label: 'Course Name',
                      controller: _nameCtrl,
                      prefixIcon: Icons.label_rounded,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Name is required'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Course Code (e.g. CS101)',
                      controller: _courseCodeCtrl,
                      prefixIcon: Icons.code_rounded,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Course code is required'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Level Code',
                            controller: _levelCodeCtrl,
                            prefixIcon: Icons.layers_rounded,
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Level code is required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () async {
                            final selectedId =
                                await showModalBottomSheet<String>(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) =>
                                      const GroupSelectorBottomSheet(),
                                );
                            if (selectedId != null) {
                              setState(() => _levelCodeCtrl.text = selectedId);
                            }
                          },
                          child: const Text('Select'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final instructor =
                                  await showModalBottomSheet<Profile>(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) =>
                                        const InstructorSelectorBottomSheet(),
                                  );
                              if (instructor != null) {
                                setState(() {
                                  _instructorId = instructor.id;
                                  _instructorName =
                                      '${instructor.firstName ?? ''} ${instructor.lastName ?? ''}'
                                          .trim();
                                });
                              }
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: kLSurface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: kLBorder),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.psychology_rounded,
                                    color: _instructorId != null
                                        ? kPrimary
                                        : kLTextSecondary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Instructor',
                                          style: TextStyle(
                                            color: kLTextSecondary.withValues(
                                              alpha: 0.8,
                                            ),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          _instructorName ??
                                              (isEdit && _instructorId != null
                                                  ? 'Loading...'
                                                  : 'Assign Instructor'),
                                          style: TextStyle(
                                            color: _instructorId != null
                                                ? kLTextPrimary
                                                : kLTextSecondary,
                                            fontSize: 14,
                                            fontWeight: _instructorId != null
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (_instructorId != null)
                                    IconButton(
                                      onPressed: () => setState(() {
                                        _instructorId = null;
                                        _instructorName = null;
                                      }),
                                      icon: const Icon(
                                        Icons.clear_rounded,
                                        size: 18,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    )
                                  else
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: kLTextSecondary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: kDanger,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel', style: TextStyle(color: kLTextSecondary)),
        ),
        LGradientButton(
          label: _saving ? 'Saving...' : 'Save',
          icon: Icons.save_rounded,
          onTap: _saving ? null : _handleSave,
          loading: _saving,
          width: 140,
          height: 44,
        ),
      ],
    );
  }
}

class _InstructorLabel extends ConsumerWidget {
  final String instructorId;

  const _InstructorLabel({required this.instructorId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userStreamProvider(instructorId));

    return userAsync.when(
      data: (user) {
        if (user == null) return const SizedBox.shrink();
        final name = '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Icon(Icons.psychology_rounded, size: 13, color: kPrimary),
              const SizedBox(width: 5),
              Text(
                'Dr. $name',
                style: const TextStyle(
                  color: kPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const ShimmerSkeleton(height: 14, borderRadius: 4),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _ConfirmDeleteCourseDialog extends StatelessWidget {
  final String title;

  const _ConfirmDeleteCourseDialog({required this.title});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kLSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kDanger.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.warning_rounded, color: kDanger, size: 22),
          ),
          const SizedBox(width: 12),
          const Text(
            'Delete Course',
            style: TextStyle(
              color: kLTextPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ],
      ),
      content: Text(
        'This will permanently delete `$title` and all its sessions from Firestore.',
        style: const TextStyle(
          color: kLTextSecondary,
          fontSize: 14,
          height: 1.5,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel', style: TextStyle(color: kLTextSecondary)),
        ),
        Container(
          decoration: BoxDecoration(
            color: kDanger.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Color(0xffDC2626),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
