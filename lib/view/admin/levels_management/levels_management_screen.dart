import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:ipresent/models/university_data_model.dart';

import '../../../core/theme/light_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../providers/groups_provider.dart';

class LevelsManagementScreen extends ConsumerWidget {
  const LevelsManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsStreamProvider);
    final groupsRepo = ref.read(groupsRepositoryProvider);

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
                    Container(
                      width: 32,
                      height: 32,
                      decoration: kPrimaryContainer(radius: 9),
                      child: const Icon(
                        Icons.layers_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Levels Management',
                      style: TextStyle(
                        color: kLTextPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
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
                          builder: (_) => _AddEditGroupDialog(
                            repository: groupsRepo,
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
                child: groupsAsync.when(
                  data: (groups) {
                    if (groups.isEmpty) {
                      return const _GroupsEmptyState();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${groups.length} level${groups.length != 1 ? 's' : ''} found',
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
                          itemCount: groups.length,
                          itemBuilder: (context, index) {
                            final group = groups[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _GroupTile(
                                group: group,
                                onEdit: () async {
                                  await showDialog<bool>(
                                    context: context,
                                    builder: (_) => _AddEditGroupDialog(
                                      repository: groupsRepo,
                                      initial: group,
                                    ),
                                  );
                                },
                                onDelete: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => _ConfirmDeleteDialog(
                                      title: group.name,
                                    ),
                                  );
                                  if (confirmed != true) return;
                                  await groupsRepo.deleteGroup(group.id);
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

class _GroupsEmptyState extends StatelessWidget {
  const _GroupsEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: kLCard(),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('No levels yet'),
          Text(
            'Add your first level in Firestore (`groups`).',
            style: TextStyle(
              color: kLTextSecondary.withOpacity(0.9),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  final UniversityDataModel group;
  final Future<void> Function() onEdit;
  final Future<void> Function() onDelete;

  const _GroupTile({
    required this.group,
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
              border: Border.all(color: kPrimary.withOpacity(0.25)),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: kPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: kLTextPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${group.universityName} • ${group.level}\n'
                  '${group.programme} • ${group.degree}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: kLTextSecondary.withOpacity(0.95),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Edit',
            onPressed: () => onEdit(),
            icon: Icon(
              Icons.edit_rounded,
              color: kPrimary,
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => onDelete(),
            icon: Icon(
              Icons.delete_outline_rounded,
              color: kDanger,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddEditGroupDialog extends StatefulWidget {
  final GroupsRepository repository;
  final UniversityDataModel? initial;

  const _AddEditGroupDialog({
    required this.repository,
    required this.initial,
  });

  @override
  State<_AddEditGroupDialog> createState() => _AddEditGroupDialogState();
}

class _AddEditGroupDialogState extends State<_AddEditGroupDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _universityNameCtrl;
  late final TextEditingController _levelCtrl;
  late final TextEditingController _programmeCtrl;
  late final TextEditingController _degreeCtrl;

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _nameCtrl = TextEditingController(text: i?.name ?? '');
    _universityNameCtrl = TextEditingController(text: i?.universityName ?? '');
    _levelCtrl = TextEditingController(text: i?.level ?? '');
    _programmeCtrl = TextEditingController(text: i?.programme ?? '');
    _degreeCtrl = TextEditingController(text: i?.degree ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _universityNameCtrl.dispose();
    _levelCtrl.dispose();
    _programmeCtrl.dispose();
    _degreeCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      if (widget.initial == null) {
        await widget.repository.createGroup(
          name: _nameCtrl.text.trim(),
          universityName: _universityNameCtrl.text.trim(),
          level: _levelCtrl.text.trim(),
          programme: _programmeCtrl.text.trim(),
          degree: _degreeCtrl.text.trim(),
        );
      } else {
        final updated = UniversityDataModel(
          id: widget.initial!.id,
          name: _nameCtrl.text.trim(),
          universityName: _universityNameCtrl.text.trim(),
          level: _levelCtrl.text.trim(),
          programme: _programmeCtrl.text.trim(),
          degree: _degreeCtrl.text.trim(),
        );
        await widget.repository.updateGroup(group: updated);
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
              color: kPrimary.withOpacity(0.12),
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
            isEdit ? 'Edit Level' : 'New Level',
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
                const SectionHeader('Group Details'),
                const SizedBox(height: 8),
                Column(
                  children: [
                    AppTextField(
                      label: 'Name',
                      controller: _nameCtrl,
                      prefixIcon: Icons.label_rounded,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'University Name',
                      controller: _universityNameCtrl,
                      prefixIcon: Icons.school_rounded,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'University name is required'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Level',
                      controller: _levelCtrl,
                      prefixIcon: Icons.layers_rounded,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Level is required' : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Programme',
                      controller: _programmeCtrl,
                      prefixIcon: Icons.menu_book_rounded,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Programme is required'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Degree',
                      controller: _degreeCtrl,
                      prefixIcon: Icons.school_rounded,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Degree is required' : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: TextStyle(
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

class _ConfirmDeleteDialog extends StatelessWidget {
  final String title;

  const _ConfirmDeleteDialog({required this.title});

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
              color: kDanger.withOpacity(0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.warning_rounded,
              color: kDanger,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Delete Level',
            style: const TextStyle(
              color: kLTextPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ],
      ),
      content: Text(
        'This will permanently delete `${title}` from Firestore.',
        style: TextStyle(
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
            color: kDanger.withOpacity(0.14),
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

