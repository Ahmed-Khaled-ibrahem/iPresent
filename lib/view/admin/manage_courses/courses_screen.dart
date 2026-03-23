import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/light_theme.dart';
import '../../../models/course_model.dart';
import '../../../providers/rtdb_providers.dart';
import 'widgets/course_dialogs.dart';
import 'widgets/course_widgets.dart';
import 'widgets/tree_widgets.dart';

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(coursesStreamProvider);

    return Scaffold(
      backgroundColor: kLBg,
      appBar: AppBar(
        backgroundColor: kLBg,
        elevation: 0,
        title: const Text('Courses'),
        leading: BackButton(color: kLTextPrimary),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: LGradientButton(
              label: 'New Course',
              icon: Icons.add_rounded,
              height: 40,
              onTap: () => _showCourseDialog(context, ref, null),
            ),
          ),
        ],
      ),
      body: coursesAsync.when(
        data: (courses) {
          if (courses.isEmpty) {
            return const CourseEmptyState(
              icon: Icons.menu_book_rounded,
              title: 'No Courses',
              subtitle: 'Tap "New Course" to add the first one.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: courses.length,
            itemBuilder: (ctx, i) => CourseCard(
              course: courses[i],
              onEdit: () => _showCourseDialog(ctx, ref, courses[i]),
              onDelete: () => _confirmDelete(ctx, ref, courses[i].id),
              onManageClasses: () => _showClassesSheet(ctx, ref, courses[i]),
            ),
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator(color: kPrimary)),
        error: (e, _) => Center(
          child: Text('Error: $e', style: const TextStyle(color: kDanger)),
        ),
      ),
    );
  }

  Future<void> _showCourseDialog(
    BuildContext context,
    WidgetRef ref,
    Course? existing,
  ) async {
    final idCtrl = TextEditingController(text: existing?.id ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AddCodeNameDialog(
        title: existing == null ? 'New Course' : 'Edit Course',
        icon: Icons.menu_book_rounded,
        codeCtrl: idCtrl,
        nameCtrl: nameCtrl,
        codeHint: 'e.g. cs201',
        nameHint: 'e.g. Computer Science Programming',
        onSave: (id, name) async {
          final course = Course(
            id: id,
            name: name,
            classes: existing?.classes ?? [],
          );
          await ref.read(rtdbRepositoryProvider).saveCourse(course);
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String courseId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteConfirmDialog(
        title: 'Delete Course',
        message: 'Delete course "$courseId"? This cannot be undone.',
      ),
    );
    if (confirm != true) return;
    try {
      await ref.read(rtdbRepositoryProvider).deleteCourse(courseId);
      if (context.mounted) showLSnack(context, 'Course deleted');
    } catch (e) {
      if (context.mounted) showLSnack(context, 'Error: $e', isError: true);
    }
  }

  void _showClassesSheet(
    BuildContext context,
    WidgetRef ref,
    Course course,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ClassesSheet(course: course),
    );
  }
}
