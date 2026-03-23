import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/light_theme.dart';
import '../../../../models/course_model.dart';
import '../../../../providers/rtdb_providers.dart';
import 'course_dialogs.dart';

class ClassesSheet extends ConsumerStatefulWidget {
  final Course course;

  const ClassesSheet({super.key, required this.course});

  @override
  ConsumerState<ClassesSheet> createState() => _ClassesSheetState();
}

class _ClassesSheetState extends ConsumerState<ClassesSheet> {
  bool _adding = false;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final coursesAsync = ref.watch(coursesStreamProvider);
    final liveClasses =
        coursesAsync.value
            ?.firstWhere(
              (c) => c.id == widget.course.id,
              orElse: () => widget.course,
            )
            .classes ??
        widget.course.classes;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: kLSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                lIconBox(Icons.calendar_month_rounded, kPrimary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Timetable',
                        style: TextStyle(
                          color: kLTextPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        widget.course.name,
                        style: const TextStyle(
                          color: kLTextSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                LOutlineButton(
                  label: 'Add Class',
                  icon: Icons.add_rounded,
                  onTap: () => setState(() => _adding = !_adding),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            child: _adding
                ? Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    padding: const EdgeInsets.all(14),
                    decoration: kLCard(radius: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'New Class Session',
                          style: TextStyle(
                            color: kLTextPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _DatePickerTile(
                                label: _selectedDate == null
                                    ? 'Pick date'
                                    : DateFormat(
                                        'MMM dd, yyyy',
                                      ).format(_selectedDate!),
                                icon: Icons.calendar_today_rounded,
                                onTap: () async {
                                  final d = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2035),
                                    builder: (ctx, child) => Theme(
                                      data: ThemeData(
                                        colorSchemeSeed: kPrimary,
                                      ),
                                      child: child!,
                                    ),
                                  );
                                  if (d != null)
                                    setState(() => _selectedDate = d);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _DatePickerTile(
                                label: _selectedTime == null
                                    ? 'Pick time'
                                    : _selectedTime!.format(context),
                                icon: Icons.access_time_rounded,
                                onTap: () async {
                                  final t = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now(),
                                    builder: (ctx, child) => Theme(
                                      data: ThemeData(
                                        colorSchemeSeed: kPrimary,
                                      ),
                                      child: child!,
                                    ),
                                  );
                                  if (t != null)
                                    setState(() => _selectedTime = t);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: LGradientButton(
                            label: _saving ? 'Adding…' : 'Add to Timetable',
                            icon: Icons.add_circle_rounded,
                            loading: _saving,
                            height: 44,
                            onTap: _selectedDate != null
                                ? () async {
                                    setState(() => _saving = true);
                                    try {
                                      final t =
                                          _selectedTime ??
                                          const TimeOfDay(hour: 0, minute: 0);
                                      final dt = DateTime(
                                        _selectedDate!.year,
                                        _selectedDate!.month,
                                        _selectedDate!.day,
                                        t.hour,
                                        t.minute,
                                      );
                                      await ref
                                          .read(rtdbRepositoryProvider)
                                          .addClassToCourse(
                                            widget.course.id,
                                            dt.toUtc().toIso8601String(),
                                          );
                                      setState(() {
                                        _adding = false;
                                        _saving = false;
                                        _selectedDate = null;
                                        _selectedTime = null;
                                      });
                                    } catch (e) {
                                      setState(() => _saving = false);
                                      showLSnack(
                                        context,
                                        'Error: $e',
                                        isError: true,
                                      );
                                    }
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          lDivider,
          Expanded(
            child: liveClasses.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_busy_rounded,
                          size: 40,
                          color: kLBorder,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No classes scheduled',
                          style: TextStyle(
                            color: kLTextSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    physics: const BouncingScrollPhysics(),
                    itemCount: liveClasses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) {
                      final cls = liveClasses[i];
                      final fmt = DateFormat('EEE, MMM dd yyyy  •  HH:mm');
                      return Container(
                        decoration: kLCard(radius: 12),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: kPrimaryGlow,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  color: kPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            fmt.format(cls.dateTime),
                            style: const TextStyle(
                              color: kLTextPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Text(
                            cls.dateTimeIso,
                            style: const TextStyle(
                              color: kLTextHint,
                              fontSize: 10,
                            ),
                          ),
                          trailing: GestureDetector(
                            onTap: () async {
                              final confirm = await showDialog<bool>(
                                context: ctx,
                                builder: (_) => const DeleteConfirmDialog(
                                  title: 'Remove Class',
                                  message:
                                      'Remove this class from the timetable?',
                                ),
                              );
                              if (confirm == true) {
                                await ref
                                    .read(rtdbRepositoryProvider)
                                    .removeClassFromCourse(
                                      widget.course.id,
                                      cls.index,
                                    );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: kDangerBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: kDanger,
                                size: 17,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: kLSurface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kLBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: kPrimary, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: kLTextPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onManageClasses;

  const CourseCard({
    super.key,
    required this.course,
    required this.onEdit,
    required this.onDelete,
    required this.onManageClasses,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: kLCard(),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: kPrimaryContainer(radius: 12),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.name,
                        style: const TextStyle(
                          color: kLTextPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'ID: ${course.id}',
                        style: const TextStyle(
                          color: kLTextSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                LBadge(
                  label: '${course.classes.length} classes',
                  color: kPrimary,
                ),
              ],
            ),
          ),
          lDivider,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                _ActionBtn(
                  icon: Icons.calendar_month_rounded,
                  label: 'Timetable',
                  color: kPrimary,
                  onTap: onManageClasses,
                ),
                const SizedBox(width: 8),
                _ActionBtn(
                  icon: Icons.edit_rounded,
                  label: 'Edit',
                  color: kWarning,
                  onTap: onEdit,
                ),
                const SizedBox(width: 8),
                _ActionBtn(
                  icon: Icons.delete_outline_rounded,
                  label: 'Delete',
                  color: kDanger,
                  onTap: onDelete,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
