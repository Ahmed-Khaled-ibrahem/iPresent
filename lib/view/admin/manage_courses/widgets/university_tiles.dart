import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/light_theme.dart';
import '../../../../models/course_model.dart';
import '../../../../models/level_model.dart';
import '../../../../models/programe_model.dart';
import '../../../../models/university_model.dart';
import '../../../../providers/rtdb_providers.dart';
import 'course_dialogs.dart';
import 'tree_widgets.dart';

class UniversityTile extends ConsumerStatefulWidget {
  final University university;

  const UniversityTile({super.key, required this.university});

  @override
  ConsumerState<UniversityTile> createState() => _UniversityTileState();
}

class _UniversityTileState extends ConsumerState<UniversityTile>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _ctrl;
  late Animation<double> _iconTurn;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _iconTurn = Tween<double>(
      begin: 0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    _expanded ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.university;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: kLCard(elevated: true),
      child: Column(
        children: [
          CourseTreeRow(
            icon: Icons.account_balance_rounded,
            iconColor: kPrimary,
            title: u.name,
            subtitle: u.code,
            badge: '${u.programmes.length} programmes',
            badgeColor: kPrimary,
            expanded: _expanded,
            iconTurn: _iconTurn,
            onToggle: _toggle,
            actions: [
              CourseIconAction(
                icon: Icons.edit_rounded,
                color: kWarning,
                onTap: () => _editUni(context, u),
              ),
              CourseIconAction(
                icon: Icons.add_rounded,
                color: kSuccess,
                tooltip: 'Add Programme',
                onTap: () => _addProgramme(context, u),
              ),
              CourseIconAction(
                icon: Icons.delete_outline_rounded,
                color: kDanger,
                onTap: () => _deleteUni(context, u.code),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            child: _expanded
                ? Column(
                    children: u.programmes.isEmpty
                        ? [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(56, 0, 16, 14),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 15,
                                    color: kLBorder,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'No programmes yet',
                                    style: TextStyle(
                                      color: kLTextHint,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ]
                        : u.programmes
                              .map(
                                (p) => ProgrammeTile(
                                  programme: p,
                                  uniCode: u.code,
                                ),
                              )
                              .toList(),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Future<void> _editUni(BuildContext context, University u) async {
    final nameCtrl = TextEditingController(text: u.name);
    await showDialog(
      context: context,
      builder: (ctx) => SimpleEditDialog(
        title: 'Edit University',
        icon: Icons.account_balance_rounded,
        iconColor: kPrimary,
        nameCtrl: nameCtrl,
        onSave: (name) async {
          await ref
              .read(rtdbRepositoryProvider)
              .setUniversityName(u.code, name);
        },
      ),
    );
  }

  Future<void> _addProgramme(BuildContext context, University u) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AddCodeNameDialog(
        title: 'Add Programme',
        icon: Icons.class_rounded,
        codeCtrl: codeCtrl,
        nameCtrl: nameCtrl,
        codeHint: 'e.g. it',
        nameHint: 'e.g. Information Technology',
        onSave: (code, name) async {
          await ref
              .read(rtdbRepositoryProvider)
              .setProgrammeName(u.code, code, name);
        },
      ),
    );
  }

  Future<void> _deleteUni(BuildContext context, String code) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteConfirmDialog(
        title: 'Delete University',
        message: 'Delete "$code" and all its data?',
      ),
    );
    if (ok == true) {
      await ref.read(rtdbRepositoryProvider).deleteUniversity(code);
    }
  }
}

class ProgrammeTile extends ConsumerStatefulWidget {
  final Programme programme;
  final String uniCode;

  const ProgrammeTile({
    super.key,
    required this.programme,
    required this.uniCode,
  });

  @override
  ConsumerState<ProgrammeTile> createState() => _ProgrammeTileState();
}

class _ProgrammeTileState extends ConsumerState<ProgrammeTile>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _ctrl;
  late Animation<double> _iconTurn;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _iconTurn = Tween<double>(
      begin: 0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    _expanded ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.programme;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(left: 16, right: 0),
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: kLBorder, width: 2)),
          ),
          child: Column(
            children: [
              CourseTreeRow(
                icon: Icons.class_rounded,
                iconColor: const Color(0xff7C3AED),
                title: p.name,
                subtitle: p.code,
                badge: '${p.levels.length} levels',
                badgeColor: const Color(0xff7C3AED),
                expanded: _expanded,
                iconTurn: _iconTurn,
                onToggle: _toggle,
                indent: 16,
                actions: [
                  CourseIconAction(
                    icon: Icons.edit_rounded,
                    color: kWarning,
                    onTap: () => _editProg(context, p),
                  ),
                  CourseIconAction(
                    icon: Icons.add_rounded,
                    color: kSuccess,
                    tooltip: 'Add Level',
                    onTap: () => _addLevel(context, p),
                  ),
                  CourseIconAction(
                    icon: Icons.delete_outline_rounded,
                    color: kDanger,
                    onTap: () => _deleteProg(context, p.code),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: _expanded
                    ? Column(
                        children: p.levels.isEmpty
                            ? [
                                const Padding(
                                  padding: EdgeInsets.fromLTRB(72, 0, 16, 14),
                                  child: Text(
                                    'No levels yet',
                                    style: TextStyle(
                                      color: kLTextHint,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ]
                            : p.levels
                                  .map(
                                    (l) => LevelTile(
                                      level: l,
                                      uniCode: widget.uniCode,
                                      progCode: p.code,
                                    ),
                                  )
                                  .toList(),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editProg(BuildContext context, Programme p) async {
    final nameCtrl = TextEditingController(text: p.name);
    await showDialog(
      context: context,
      builder: (ctx) => SimpleEditDialog(
        title: 'Edit Programme',
        icon: Icons.class_rounded,
        iconColor: const Color(0xff7C3AED),
        nameCtrl: nameCtrl,
        onSave: (name) async {
          await ref
              .read(rtdbRepositoryProvider)
              .setProgrammeName(widget.uniCode, p.code, name);
        },
      ),
    );
  }

  Future<void> _addLevel(BuildContext context, Programme p) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AddCodeNameDialog(
        title: 'Add Level',
        icon: Icons.layers_rounded,
        codeCtrl: codeCtrl,
        nameCtrl: nameCtrl,
        codeHint: 'e.g. l1',
        nameHint: 'e.g. Level 1',
        onSave: (code, name) async {
          await ref
              .read(rtdbRepositoryProvider)
              .setLevelName(widget.uniCode, p.code, code, name);
        },
      ),
    );
  }

  Future<void> _deleteProg(BuildContext context, String code) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteConfirmDialog(
        title: 'Delete Programme',
        message: 'Delete programme "$code" and all its levels?',
      ),
    );
    if (ok == true) {
      await ref
          .read(rtdbRepositoryProvider)
          .deleteProgramme(widget.uniCode, code);
    }
  }
}

class LevelTile extends ConsumerWidget {
  final Level level;
  final String uniCode;
  final String progCode;

  const LevelTile({
    super.key,
    required this.level,
    required this.uniCode,
    required this.progCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = level;

    return Container(
      margin: const EdgeInsets.only(left: 16),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: kLBorder, width: 2)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: kLSurface2,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kLBorder),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    lIconBox(Icons.layers_rounded, kSuccess),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.name,
                            style: const TextStyle(
                              color: kLTextPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            l.code,
                            style: const TextStyle(
                              color: kLTextSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CourseIconAction(
                      icon: Icons.edit_rounded,
                      color: kWarning,
                      onTap: () => _editLevel(context, ref, l),
                    ),
                    const SizedBox(width: 4),
                    CourseIconAction(
                      icon: Icons.playlist_add_rounded,
                      color: kPrimary,
                      tooltip: 'Assign Courses',
                      onTap: () => _assignCourses(context, ref, l),
                    ),
                    const SizedBox(width: 4),
                    CourseIconAction(
                      icon: Icons.delete_outline_rounded,
                      color: kDanger,
                      onTap: () => _deleteLevel(context, ref),
                    ),
                  ],
                ),
              ),
              if (l.courseIds.isNotEmpty) ...[
                lDivider,
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: l.courseIds
                        .map(
                          (id) => _CourseChip(
                            courseId: id,
                            onRemove: () async {
                              final updated = List<String>.from(l.courseIds)
                                ..remove(id);
                              await ref
                                  .read(rtdbRepositoryProvider)
                                  .setLevelCourses(
                                    uniCode,
                                    progCode,
                                    l.code,
                                    updated,
                                  );
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editLevel(
    BuildContext context,
    WidgetRef ref,
    Level l,
  ) async {
    final nameCtrl = TextEditingController(text: l.name);
    await showDialog(
      context: context,
      builder: (ctx) => SimpleEditDialog(
        title: 'Edit Level',
        icon: Icons.layers_rounded,
        iconColor: kSuccess,
        nameCtrl: nameCtrl,
        onSave: (name) async {
          await ref
              .read(rtdbRepositoryProvider)
              .setLevelName(uniCode, progCode, l.code, name);
        },
      ),
    );
  }

  Future<void> _assignCourses(
    BuildContext context,
    WidgetRef ref,
    Level l,
  ) async {
    final courses = ref.read(coursesStreamProvider).value ?? [];
    if (courses.isEmpty) {
      showLSnack(context, 'No courses available. Create courses first.');
      return;
    }
    await showDialog(
      context: context,
      builder: (ctx) => CourseAssignDialog(
        level: l,
        allCourses: courses,
        onSave: (selected) async {
          await ref
              .read(rtdbRepositoryProvider)
              .setLevelCourses(uniCode, progCode, l.code, selected);
        },
      ),
    );
  }

  Future<void> _deleteLevel(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteConfirmDialog(
        title: 'Delete Level',
        message: 'Delete level "${level.code}"?',
      ),
    );
    if (ok == true) {
      await ref
          .read(rtdbRepositoryProvider)
          .deleteLevel(uniCode, progCode, level.code);
    }
  }
}

class _CourseChip extends StatelessWidget {
  final String courseId;
  final VoidCallback onRemove;

  const _CourseChip({required this.courseId, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: kPrimaryGlow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kPrimary.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.menu_book_rounded, size: 12, color: kPrimary),
          const SizedBox(width: 5),
          Text(
            courseId,
            style: const TextStyle(
              color: kPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded, size: 13, color: kPrimary),
          ),
        ],
      ),
    );
  }
}
