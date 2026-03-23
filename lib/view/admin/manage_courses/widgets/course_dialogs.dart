import 'package:flutter/material.dart';
import '../../../../core/theme/light_theme.dart';
import '../../../../models/course_model.dart';
import '../../../../models/level_model.dart';

class SimpleEditDialog extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final TextEditingController nameCtrl;
  final Future<void> Function(String name) onSave;

  const SimpleEditDialog({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.nameCtrl,
    required this.onSave,
  });

  @override
  State<SimpleEditDialog> createState() => _SimpleEditDialogState();
}

class _SimpleEditDialogState extends State<SimpleEditDialog> {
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

class AddCodeNameDialog extends StatefulWidget {
  final String title;
  final IconData icon;
  final TextEditingController codeCtrl;
  final TextEditingController nameCtrl;
  final String codeHint;
  final String nameHint;
  final Future<void> Function(String code, String name) onSave;

  const AddCodeNameDialog({
    super.key,
    required this.title,
    required this.icon,
    required this.codeCtrl,
    required this.nameCtrl,
    required this.codeHint,
    required this.nameHint,
    required this.onSave,
  });

  @override
  State<AddCodeNameDialog> createState() => _AddCodeNameDialogState();
}

class _AddCodeNameDialogState extends State<AddCodeNameDialog> {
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

class DeleteConfirmDialog extends StatelessWidget {
  final String title;
  final String message;

  const DeleteConfirmDialog({
    super.key,
    required this.title,
    required this.message,
  });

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

class CourseAssignDialog extends StatefulWidget {
  final Level level;
  final List<Course> allCourses;
  final Future<void> Function(List<String>) onSave;

  const CourseAssignDialog({
    super.key,
    required this.level,
    required this.allCourses,
    required this.onSave,
  });

  @override
  State<CourseAssignDialog> createState() => _CourseAssignDialogState();
}

class _CourseAssignDialogState extends State<CourseAssignDialog> {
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
            const Text(
              'Select courses to assign to this level:',
              style: TextStyle(color: kLTextSecondary, fontSize: 13),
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
