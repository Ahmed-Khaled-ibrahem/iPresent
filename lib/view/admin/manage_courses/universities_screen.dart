import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/view/admin/manage_courses/rtdb_models.dart';
import '../../../core/theme/light_theme.dart';
import 'rtdb_providers.dart';

class UniversitiesScreen extends ConsumerWidget {
  const UniversitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unisAsync = ref.watch(universitiesStreamProvider);

    return Scaffold(
      backgroundColor: kLBg,
      appBar: AppBar(
        backgroundColor: kLBg,
        elevation: 0,
        title: const Text('Universities'),
        leading: BackButton(color: kLTextPrimary),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: LGradientButton(
              label: 'Add University',
              icon: Icons.add_rounded,
              height: 40,
              onTap: () => _showUniDialog(context, ref, null),
            ),
          ),
        ],
      ),
      body: unisAsync.when(
        data: (unis) {
          if (unis.isEmpty) {
            return _EmptyState(
              icon: Icons.account_balance_rounded,
              title: 'No Universities',
              subtitle: 'Tap "Add University" to get started.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: unis.length,
            itemBuilder: (ctx, i) => _UniversityTile(university: unis[i]),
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

  Future<void> _showUniDialog(
    BuildContext context,
    WidgetRef ref,
    RtdbUniversity? existing,
  ) async {
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final repo = ref.read(rtdbRepositoryProvider);
    bool saving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: kLSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              lIconBox(Icons.account_balance_rounded, kPrimary),
              const SizedBox(width: 12),
              Text(
                existing == null ? 'Add University' : 'Edit University',
                style: const TextStyle(
                  color: kLTextPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LTextField(
                  label: 'University Code',
                  hint: 'e.g. ci',
                  controller: codeCtrl,
                  enabled: existing == null,
                  prefixIcon: Icons.tag_rounded,
                ),
                const SizedBox(height: 14),
                LTextField(
                  label: 'University Name',
                  hint: 'e.g. Computer and Science',
                  controller: nameCtrl,
                  prefixIcon: Icons.title_rounded,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: kLTextSecondary),
              ),
            ),
            LGradientButton(
              label: saving ? 'Saving…' : 'Save',
              loading: saving,
              height: 40,
              onTap: () async {
                final code = codeCtrl.text.trim();
                final name = nameCtrl.text.trim();
                if (code.isEmpty || name.isEmpty) return;
                setState(() => saving = true);
                try {
                  await repo.setUniversityName(code, name);
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  setState(() => saving = false);
                  if (ctx.mounted) showLSnack(ctx, 'Error: $e', isError: true);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─── University Tile (expandable) ─────────────────────────────────────────────
class _UniversityTile extends ConsumerStatefulWidget {
  final RtdbUniversity university;

  const _UniversityTile({required this.university});

  @override
  ConsumerState<_UniversityTile> createState() => _UniversityTileState();
}

class _UniversityTileState extends ConsumerState<_UniversityTile>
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
          // University row
          _TreeRow(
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
              _IconAction(
                icon: Icons.edit_rounded,
                color: kWarning,
                onTap: () => _editUni(context, u),
              ),
              _IconAction(
                icon: Icons.add_rounded,
                color: kSuccess,
                tooltip: 'Add Programme',
                onTap: () => _addProgramme(context, u),
              ),
              _IconAction(
                icon: Icons.delete_outline_rounded,
                color: kDanger,
                onTap: () => _deleteUni(context, u.code),
              ),
            ],
          ),

          // Programmes
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            child: _expanded
                ? Column(
                    children: u.programmes.isEmpty
                        ? [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(56, 0, 16, 14),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 15,
                                    color: kLBorder,
                                  ),
                                  const SizedBox(width: 8),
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
                                (p) => _ProgrammeTile(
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

  Future<void> _editUni(BuildContext context, RtdbUniversity u) async {
    final nameCtrl = TextEditingController(text: u.name);
    await showDialog(
      context: context,
      builder: (ctx) => _SimpleEditDialog(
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

  Future<void> _addProgramme(BuildContext context, RtdbUniversity u) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => _AddCodeNameDialog(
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
      builder: (_) => _DeleteConfirmDialog(
        title: 'Delete University',
        message: 'Delete "$code" and all its data?',
      ),
    );
    if (ok == true) {
      await ref.read(rtdbRepositoryProvider).deleteUniversity(code);
    }
  }
}

// ─── Programme Tile ───────────────────────────────────────────────────────────
class _ProgrammeTile extends ConsumerStatefulWidget {
  final RtdbProgramme programme;
  final String uniCode;

  const _ProgrammeTile({required this.programme, required this.uniCode});

  @override
  ConsumerState<_ProgrammeTile> createState() => _ProgrammeTileState();
}

class _ProgrammeTileState extends ConsumerState<_ProgrammeTile>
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
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: kLBorder, width: 2)),
          ),
          child: Column(
            children: [
              _TreeRow(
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
                  _IconAction(
                    icon: Icons.edit_rounded,
                    color: kWarning,
                    onTap: () => _editProg(context, p),
                  ),
                  _IconAction(
                    icon: Icons.add_rounded,
                    color: kSuccess,
                    tooltip: 'Add Level',
                    onTap: () => _addLevel(context, p),
                  ),
                  _IconAction(
                    icon: Icons.delete_outline_rounded,
                    color: kDanger,
                    onTap: () => _deleteProg(context, p.code),
                  ),
                ],
              ),

              // Levels
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: _expanded
                    ? Column(
                        children: p.levels.isEmpty
                            ? [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    72,
                                    0,
                                    16,
                                    14,
                                  ),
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
                                    (l) => _LevelTile(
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

  Future<void> _editProg(BuildContext context, RtdbProgramme p) async {
    final nameCtrl = TextEditingController(text: p.name);
    await showDialog(
      context: context,
      builder: (ctx) => _SimpleEditDialog(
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

  Future<void> _addLevel(BuildContext context, RtdbProgramme p) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => _AddCodeNameDialog(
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
      builder: (_) => _DeleteConfirmDialog(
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

// ─── Level Tile ───────────────────────────────────────────────────────────────
class _LevelTile extends ConsumerWidget {
  final RtdbLevel level;
  final String uniCode;
  final String progCode;

  const _LevelTile({
    required this.level,
    required this.uniCode,
    required this.progCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = level;

    return Container(
      margin: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(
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
                    _IconAction(
                      icon: Icons.edit_rounded,
                      color: kWarning,
                      onTap: () => _editLevel(context, ref, l),
                    ),
                    const SizedBox(width: 4),
                    _IconAction(
                      icon: Icons.playlist_add_rounded,
                      color: kPrimary,
                      tooltip: 'Assign Courses',
                      onTap: () => _assignCourses(context, ref, l),
                    ),
                    const SizedBox(width: 4),
                    _IconAction(
                      icon: Icons.delete_outline_rounded,
                      color: kDanger,
                      onTap: () => _deleteLevel(context, ref),
                    ),
                  ],
                ),
              ),

              // Assigned courses chips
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
    RtdbLevel l,
  ) async {
    final nameCtrl = TextEditingController(text: l.name);
    await showDialog(
      context: context,
      builder: (ctx) => _SimpleEditDialog(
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
    RtdbLevel l,
  ) async {
    final courses = ref.read(coursesStreamProvider).value ?? [];
    if (courses.isEmpty) {
      showLSnack(context, 'No courses available. Create courses first.');
      return;
    }
    await showDialog(
      context: context,
      builder: (ctx) => _CourseAssignDialog(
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
      builder: (_) => _DeleteConfirmDialog(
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

// ─── Course Assign Dialog ─────────────────────────────────────────────────────
class _CourseAssignDialog extends StatefulWidget {
  final RtdbLevel level;
  final List<RtdbCourse> allCourses;
  final Future<void> Function(List<String>) onSave;

  const _CourseAssignDialog({
    required this.level,
    required this.allCourses,
    required this.onSave,
  });

  @override
  State<_CourseAssignDialog> createState() => _CourseAssignDialogState();
}

class _CourseAssignDialogState extends State<_CourseAssignDialog> {
  late Set<String> _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = Set.from(widget.level.courseIds);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kLSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          lIconBox(Icons.playlist_add_rounded, kPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Assign Courses',
                  style: TextStyle(
                    color: kLTextPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Text(
                  'Level: ${widget.level.name}',
                  style: const TextStyle(color: kLTextSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select courses to assign to this level:',
              style: const TextStyle(color: kLTextSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(maxHeight: 320),
              child: SingleChildScrollView(
                child: Column(
                  children: widget.allCourses.map((c) {
                    final checked = _selected.contains(c.id);
                    return GestureDetector(
                      onTap: () => setState(() {
                        if (checked) {
                          _selected.remove(c.id);
                        } else {
                          _selected.add(c.id);
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: checked ? kPrimaryGlow : kLSurface2,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: checked
                                ? kPrimary.withOpacity(0.4)
                                : kLBorder,
                            width: checked ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: checked ? kPrimary : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: checked ? kPrimary : kLBorder,
                                  width: 1.5,
                                ),
                              ),
                              child: checked
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.name,
                                    style: TextStyle(
                                      color: checked ? kPrimary : kLTextPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    c.id,
                                    style: const TextStyle(
                                      color: kLTextSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: kLTextSecondary)),
        ),
        LGradientButton(
          label: _saving ? 'Saving…' : 'Save Assignment',
          loading: _saving,
          height: 40,
          onTap: () async {
            setState(() => _saving = true);
            try {
              await widget.onSave(_selected.toList());
              if (context.mounted) Navigator.pop(context);
            } catch (e) {
              setState(() => _saving = false);
              if (context.mounted)
                showLSnack(context, 'Error: $e', isError: true);
            }
          },
        ),
      ],
    );
  }
}

// ─── Tree Row widget ──────────────────────────────────────────────────────────
class _TreeRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String badge;
  final Color badgeColor;
  final bool expanded;
  final Animation<double> iconTurn;
  final VoidCallback onToggle;
  final double indent;
  final List<Widget> actions;

  const _TreeRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
    required this.expanded,
    required this.iconTurn,
    required this.onToggle,
    this.indent = 0,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14 + indent, 12, 12, 12),
      child: Row(
        children: [
          lIconBox(icon, iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: kLTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: kLTextSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      LBadge(label: badge, color: badgeColor),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ...actions,
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: kLSurface2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: RotationTransition(
                turns: iconTurn,
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: kLTextSecondary,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? tooltip;

  const _IconAction({
    required this.icon,
    required this.color,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Tooltip(
        message: tooltip ?? '',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
        ),
      ),
    );
  }
}

// ─── Reusable dialogs ─────────────────────────────────────────────────────────
class _SimpleEditDialog extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final TextEditingController nameCtrl;
  final Future<void> Function(String name) onSave;

  const _SimpleEditDialog({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.nameCtrl,
    required this.onSave,
  });

  @override
  State<_SimpleEditDialog> createState() => _SimpleEditDialogState();
}

class _SimpleEditDialogState extends State<_SimpleEditDialog> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kLSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          lIconBox(widget.icon, widget.iconColor),
          const SizedBox(width: 12),
          Text(
            widget.title,
            style: const TextStyle(
              color: kLTextPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 300,
        child: LTextField(
          label: 'Name',
          controller: widget.nameCtrl,
          prefixIcon: Icons.title_rounded,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: kLTextSecondary)),
        ),
        LGradientButton(
          label: _saving ? 'Saving…' : 'Save',
          loading: _saving,
          height: 40,
          onTap: () async {
            final name = widget.nameCtrl.text.trim();
            if (name.isEmpty) return;
            setState(() => _saving = true);
            try {
              await widget.onSave(name);
              if (context.mounted) Navigator.pop(context);
            } catch (e) {
              setState(() => _saving = false);
              if (context.mounted)
                showLSnack(context, 'Error: $e', isError: true);
            }
          },
        ),
      ],
    );
  }
}

class _AddCodeNameDialog extends StatefulWidget {
  final String title;
  final IconData icon;
  final TextEditingController codeCtrl;
  final TextEditingController nameCtrl;
  final String codeHint;
  final String nameHint;
  final Future<void> Function(String code, String name) onSave;

  const _AddCodeNameDialog({
    required this.title,
    required this.icon,
    required this.codeCtrl,
    required this.nameCtrl,
    required this.codeHint,
    required this.nameHint,
    required this.onSave,
  });

  @override
  State<_AddCodeNameDialog> createState() => _AddCodeNameDialogState();
}

class _AddCodeNameDialogState extends State<_AddCodeNameDialog> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kLSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          lIconBox(widget.icon, kPrimary),
          const SizedBox(width: 12),
          Text(
            widget.title,
            style: const TextStyle(
              color: kLTextPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LTextField(
              label: 'Code',
              hint: widget.codeHint,
              controller: widget.codeCtrl,
              prefixIcon: Icons.tag_rounded,
            ),
            const SizedBox(height: 14),
            LTextField(
              label: 'Name',
              hint: widget.nameHint,
              controller: widget.nameCtrl,
              prefixIcon: Icons.title_rounded,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: kLTextSecondary)),
        ),
        LGradientButton(
          label: _saving ? 'Saving…' : 'Add',
          loading: _saving,
          height: 40,
          onTap: () async {
            final code = widget.codeCtrl.text.trim();
            final name = widget.nameCtrl.text.trim();
            if (code.isEmpty || name.isEmpty) return;
            setState(() => _saving = true);
            try {
              await widget.onSave(code, name);
              if (context.mounted) Navigator.pop(context);
            } catch (e) {
              setState(() => _saving = false);
              if (context.mounted)
                showLSnack(context, 'Error: $e', isError: true);
            }
          },
        ),
      ],
    );
  }
}

class _DeleteConfirmDialog extends StatelessWidget {
  final String title;
  final String message;

  const _DeleteConfirmDialog({required this.title, required this.message});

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
              color: kDangerBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.warning_rounded, color: kDanger, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: kLTextPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        message,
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
            color: kDangerBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: kDanger, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: kPrimaryGlow,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: kPrimary, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: kLTextPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: kLTextSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
