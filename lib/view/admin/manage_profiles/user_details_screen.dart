import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/profile.dart';
import '../../../providers/users_provider.dart';

class UserDetailsScreen extends ConsumerStatefulWidget {
  final String userId;

  const UserDetailsScreen({super.key, required this.userId});

  @override
  ConsumerState<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends ConsumerState<UserDetailsScreen>
    with SingleTickerProviderStateMixin {
  bool _editing = false;
  bool _saving = false;
  bool _deleting = false;
  late AnimationController _editAnim;
  late Animation<double> _editScale;

  // Edit controllers
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _uniIdCtrl = TextEditingController();
  final _phoneIdCtrl = TextEditingController();
  final _phoneModelCtrl = TextEditingController();
  final _levelCodeCtrl = TextEditingController();
  UserRole? _selectedRole;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _editAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _editScale = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _editAnim, curve: Curves.easeOutBack));
  }

  void _populate(Profile p) {
    _firstNameCtrl.text = p.firstName ?? '';
    _lastNameCtrl.text = p.lastName ?? '';
    _emailCtrl.text = p.email;
    _uniIdCtrl.text = p.universityId ?? '';
    _phoneIdCtrl.text = p.phoneId ?? '';
    _phoneModelCtrl.text = p.phoneModel ?? '';
    _levelCodeCtrl.text = p.levelCode ?? '';
    _selectedRole = p.role;
  }

  @override
  void dispose() {
    _editAnim.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _uniIdCtrl.dispose();
    _phoneIdCtrl.dispose();
    _phoneModelCtrl.dispose();
    _levelCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveChanges(Profile original) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final updated = Profile(
        id: original.id,
        role: _selectedRole ?? original.role,
        email: _emailCtrl.text.trim(),
        firstName: _firstNameCtrl.text.trim().isEmpty
            ? null
            : _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim().isEmpty
            ? null
            : _lastNameCtrl.text.trim(),
        profilePictureUrl: original.profilePictureUrl,
        universityId: _uniIdCtrl.text.trim().isEmpty
            ? null
            : _uniIdCtrl.text.trim(),
        createdAt: original.createdAt,
        updatedAt: DateTime.now(),
        phoneId: _phoneIdCtrl.text.trim().isEmpty
            ? null
            : _phoneIdCtrl.text.trim(),
        phoneModel: _phoneModelCtrl.text.trim().isEmpty
            ? null
            : _phoneModelCtrl.text.trim(),
        lastTimeReLinked: original.lastTimeReLinked,
        levelCode: _levelCodeCtrl.text.trim().isEmpty
            ? null
            : _levelCodeCtrl.text.trim(),
      );
      await ref.read(usersRepositoryProvider).updateProfile(updated);
      if (mounted) {
        setState(() {
          _editing = false;
          _saving = false;
        });
        _editAnim.reverse();
        _showSnack('Profile updated successfully', isError: false);
      }
    } catch (e) {
      setState(() => _saving = false);
      _showSnack('Failed to save: $e', isError: true);
    }
  }

  Future<void> _confirmDelete(String userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(),
    );
    if (confirm != true) return;
    setState(() => _deleting = true);
    try {
      await ref.read(usersRepositoryProvider).deleteUser(userId);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _deleting = false);
      _showSnack('Failed to delete: $e', isError: true);
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? kAdminColor : kStudentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userStreamProvider(widget.userId));

    return Scaffold(
      body: userAsync.when(
        data: (profile) {
          if (profile == null) {
            return const Center(
              child: Text(
                'User not found',
                style: TextStyle(color: kTextSecondary),
              ),
            );
          }
          return _buildContent(profile);
        },
        loading: () =>
            const Center(child: CircularProgressIndicator(color: kPrimary)),
        error: (e, _) => Center(
          child: Text('Error: $e', style: const TextStyle(color: kAdminColor)),
        ),
      ),
    );
  }

  Widget _buildContent(Profile profile) {
    final color = roleColor(profile.role.name);
    final initials = _initials(profile);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Sliver App Bar ────────────────────────────────────────────────────
        SliverAppBar(
          expandedHeight: 240,
          pinned: true,
          backgroundColor: kPrimary,
          elevation: 0,
          leading: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: kSurface2,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: kBorder),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: kTextPrimary,
                size: 18,
              ),
            ),
          ),
          actions: [
            // Edit / Done button
            Padding(
              padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
              child: GestureDetector(
                onTap: () {
                  if (!_editing) _populate(profile);
                  setState(() => _editing = !_editing);
                  _editing ? _editAnim.forward() : _editAnim.reverse();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 0,
                  ),
                  decoration: BoxDecoration(
                    gradient: _editing ? null : kPrimaryGradient,
                    color: _editing ? kSurface2 : null,
                    borderRadius: BorderRadius.circular(10),
                    border: _editing ? Border.all(color: kBorder) : null,
                    boxShadow: _editing
                        ? null
                        : [
                            BoxShadow(
                              color: kPrimary.withOpacity(0.35),
                              blurRadius: 10,
                            ),
                          ],
                  ),
                  child: Center(
                    child: Text(
                      _editing ? 'Cancel' : 'Edit',
                      style: TextStyle(
                        color: _editing ? kTextSecondary : Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: _ProfileHeader(
              profile: profile,
              color: color,
              initials: initials,
            ),
          ),
        ),

        // ── Body ─────────────────────────────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutBack,
              child: _editing
                  ? ScaleTransition(
                      key: const ValueKey('edit'),
                      scale: _editScale,
                      child: _EditForm(
                        profile: profile,
                        firstNameCtrl: _firstNameCtrl,
                        lastNameCtrl: _lastNameCtrl,
                        emailCtrl: _emailCtrl,
                        uniIdCtrl: _uniIdCtrl,
                        phoneIdCtrl: _phoneIdCtrl,
                        phoneModelCtrl: _phoneModelCtrl,
                        levelCodeCtrl: _levelCodeCtrl,
                        selectedRole: _selectedRole ?? profile.role,
                        onRoleChanged: (r) => setState(() => _selectedRole = r),
                        formKey: _formKey,
                        onSave: () => _saveChanges(profile),
                        saving: _saving,
                      ),
                    )
                  : _ViewDetails(
                      key: const ValueKey('view'),
                      profile: profile,
                      onDelete: () => _confirmDelete(profile.id),
                      deleting: _deleting,
                    ),
            ),
          ),
        ),
      ],
    );
  }

  String _initials(Profile p) {
    final f = p.firstName?.isNotEmpty == true ? p.firstName![0] : '';
    final l = p.lastName?.isNotEmpty == true ? p.lastName![0] : '';
    return (f + l).toUpperCase().isEmpty ? '?' : (f + l).toUpperCase();
  }
}

// ─── Profile Header ───────────────────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  final Profile profile;
  final Color color;
  final String initials;

  const _ProfileHeader({
    required this.profile,
    required this.color,
    required this.initials,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), kPrimaryLight],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          // Avatar
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [color.withOpacity(0.3), color.withOpacity(0.05)],
              ),
              border: Border.all(color: color.withOpacity(0.5), width: 2.5),
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.4), blurRadius: 20),
              ],
            ),
            child: profile.profilePictureUrl != null
                ? ClipOval(
                    child: Image.network(
                      profile.profilePictureUrl!,
                      fit: BoxFit.cover,
                    ),
                  )
                : Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        color: color,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          // Name
          Text(
            '${profile.firstName ?? ''} ${profile.lastName ?? ''}'
                    .trim()
                    .isEmpty
                ? profile.email
                : '${profile.firstName ?? ''} ${profile.lastName ?? ''}'.trim(),
            style: const TextStyle(
              color: kTextPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 6),
          // Role badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(roleIcon(profile.role.name), color: color, size: 14),
                const SizedBox(width: 6),
                Text(
                  profile.role.name.toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── View Details ─────────────────────────────────────────────────────────────
class _ViewDetails extends StatelessWidget {
  final Profile profile;
  final VoidCallback onDelete;
  final bool deleting;

  const _ViewDetails({
    super.key,
    required this.profile,
    required this.onDelete,
    required this.deleting,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM dd, yyyy · HH:mm');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Account Info
        const SectionHeader('Account Information'),
        _InfoCard(
          children: [
            _InfoRow(
              icon: Icons.email_rounded,
              label: 'Email',
              value: profile.email,
            ),
            _InfoRow(
              icon: Icons.badge_rounded,
              label: 'User ID',
              value: profile.id,
              copyable: true,
            ),
            if (profile.universityId != null)
              _InfoRow(
                icon: Icons.school_rounded,
                label: 'University ID',
                value: profile.universityId!,
              ),
            if (profile.levelCode != null)
              _InfoRow(
                icon: Icons.layers_rounded,
                label: 'Level',
                value: profile.levelCode!,
              ),
          ],
        ),

        const SizedBox(height: 20),

        // Device Info
        if (profile.phoneId != null || profile.phoneModel != null) ...[
          const SectionHeader('Device Information'),
          _InfoCard(
            children: [
              if (profile.phoneModel != null)
                _InfoRow(
                  icon: Icons.phone_android_rounded,
                  label: 'Phone Model',
                  value: profile.phoneModel!,
                ),
              if (profile.phoneId != null)
                _InfoRow(
                  icon: Icons.fingerprint_rounded,
                  label: 'Phone ID',
                  value: profile.phoneId!,
                  copyable: true,
                ),
              if (profile.lastTimeReLinked != null)
                _InfoRow(
                  icon: Icons.link_rounded,
                  label: 'Last Re-linked',
                  value: fmt.format(profile.lastTimeReLinked!),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],

        // Timestamps
        const SectionHeader('Timestamps'),
        _InfoCard(
          children: [
            _InfoRow(
              icon: Icons.calendar_today_rounded,
              label: 'Created',
              value: fmt.format(profile.createdAt),
            ),
            _InfoRow(
              icon: Icons.update_rounded,
              label: 'Updated',
              value: fmt.format(profile.updatedAt),
            ),
          ],
        ),

        const SizedBox(height: 30),

        // Delete button
        SizedBox(
          width: double.infinity,
          child: GradientButton(
            label: deleting ? 'Deleting...' : 'Delete Account',
            icon: Icons.delete_forever_rounded,
            onTap: deleting ? null : onDelete,
            loading: deleting,
            color: kAdminColor,
          ),
        ),
        const SizedBox(height: 10),

        Center(
          child: Text(
            'This action cannot be undone',
            style: TextStyle(color: kAdminColor.withOpacity(0.6), fontSize: 12),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;

  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(4),
      child: Column(
        children: children
            .asMap()
            .entries
            .map(
              (e) => Column(
                children: [
                  e.value,
                  if (e.key < children.length - 1)
                    Divider(
                      height: 1,
                      color: kBorder,
                      indent: 52,
                      endIndent: 16,
                    ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool copyable;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: kPrimaryGlow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: kPrimary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle( fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (copyable)
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Copied!'),
                    duration: const Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    backgroundColor: kPrimary,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: kPrimaryGlow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.copy_rounded,
                  color: kPrimary,
                  size: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Edit Form ────────────────────────────────────────────────────────────────
class _EditForm extends StatelessWidget {
  final Profile profile;
  final TextEditingController firstNameCtrl;
  final TextEditingController lastNameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController uniIdCtrl;
  final TextEditingController phoneIdCtrl;
  final TextEditingController phoneModelCtrl;
  final TextEditingController levelCodeCtrl;
  final UserRole selectedRole;
  final void Function(UserRole) onRoleChanged;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSave;
  final bool saving;

  const _EditForm({
    required this.profile,
    required this.firstNameCtrl,
    required this.lastNameCtrl,
    required this.emailCtrl,
    required this.uniIdCtrl,
    required this.phoneIdCtrl,
    required this.phoneModelCtrl,
    required this.levelCodeCtrl,
    required this.selectedRole,
    required this.onRoleChanged,
    required this.formKey,
    required this.onSave,
    required this.saving,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Personal Information'),
          Container(
            decoration: kGlassCard(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'First Name',
                        controller: firstNameCtrl,
                        prefixIcon: Icons.person_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'Last Name',
                        controller: lastNameCtrl,
                        prefixIcon: Icons.person_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Email',
                  controller: emailCtrl,
                  prefixIcon: Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v?.isEmpty == true ? 'Email is required' : null,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'University ID',
                  controller: uniIdCtrl,
                  prefixIcon: Icons.school_rounded,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Level Code',
                  controller: levelCodeCtrl,
                  prefixIcon: Icons.layers_rounded,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const SectionHeader('Role'),
          _RoleSelector(selected: selectedRole, onChanged: onRoleChanged),

          const SizedBox(height: 20),
          const SectionHeader('Device Information'),
          Container(
            decoration: kGlassCard(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                AppTextField(
                  label: 'Phone Model',
                  controller: phoneModelCtrl,
                  prefixIcon: Icons.phone_android_rounded,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Phone ID',
                  controller: phoneIdCtrl,
                  prefixIcon: Icons.fingerprint_rounded,
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: GradientButton(
              label: 'Save Changes',
              icon: Icons.save_rounded,
              onTap: onSave,
              loading: saving,
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class _RoleSelector extends StatelessWidget {
  final UserRole selected;
  final void Function(UserRole) onChanged;

  const _RoleSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: kGlassCard(),
      padding: const EdgeInsets.all(8),
      child: Row(
        children: UserRole.values.map((role) {
          final isSelected = selected == role;
          final color = roleColor(role.name);
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(role),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(4),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? color.withOpacity(0.5)
                        : Colors.transparent,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      roleIcon(role.name),
                      color: isSelected ? color : kTextSecondary,
                      size: 22,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      role.name[0].toUpperCase() + role.name.substring(1),
                      style: TextStyle(
                        color: isSelected ? color : kTextSecondary,
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Delete Dialog ────────────────────────────────────────────────────────────
class _DeleteDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kAdminColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.warning_rounded,
              color: kAdminColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Delete Account',
            style: TextStyle(color: kTextPrimary, fontSize: 18),
          ),
        ],
      ),
      content: const Text(
        'This will permanently delete the user account and all associated data. This action cannot be undone.',
        style: TextStyle(color: kTextSecondary, fontSize: 14, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel', style: TextStyle(color: kTextSecondary)),
        ),
        Container(
          decoration: BoxDecoration(
            color: kAdminColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: kAdminColor, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
