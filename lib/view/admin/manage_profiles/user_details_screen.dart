import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/light_theme.dart';
import '../../../../models/profile.dart';
import '../../../../providers/users_provider.dart';
import 'widgets/delete_user_dialog.dart';
import 'widgets/user_edit_form.dart';
import 'widgets/user_profile_header.dart';
import 'widgets/user_view_details.dart';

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
        showLSnack(context, 'Profile updated successfully');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showLSnack(context, 'Failed to save: $e', isError: true);
      }
    }
  }

  Future<void> _confirmDelete(String userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => const DeleteUserDialog(),
    );
    if (confirm != true) return;
    setState(() => _deleting = true);
    try {
      await ref.read(usersRepositoryProvider).deleteUser(userId);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _deleting = false);
        showLSnack(context, 'Failed to delete: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userStreamProvider(widget.userId));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: userAsync.when(
          data: (profile) {
            if (profile == null) {
              return const Center(
                child: Text(
                  'User not found',
                  style: TextStyle(color: kLTextSecondary),
                ),
              );
            }
            return _buildContent(profile);
          },
          loading: () =>
              const Center(child: CircularProgressIndicator(color: kPrimary)),
          error: (e, _) => Center(
            child: Text('Error: $e', style: const TextStyle(color: kDanger)),
          ),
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
        SliverAppBar(
          expandedHeight: 240,
          pinned: true,
          backgroundColor: kPrimary,
          elevation: 0,
          leading: Center(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16, top: 12, bottom: 12),
              child: GestureDetector(
                onTap: () {
                  if (!_editing) _populate(profile);
                  setState(() => _editing = !_editing);
                  _editing ? _editAnim.forward() : _editAnim.reverse();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: _editing
                        ? Colors.white.withValues(alpha: 0.2)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: _editing
                        ? Border.all(color: Colors.white.withValues(alpha: 0.3))
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      _editing ? 'Cancel' : 'Edit',
                      style: TextStyle(
                        color: _editing ? Colors.white : kPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: UserProfileHeader(
              profile: profile,
              color: color,
              initials: initials,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              child: _editing
                  ? ScaleTransition(
                      key: const ValueKey('edit'),
                      scale: _editScale,
                      child: UserEditForm(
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
                  : UserViewDetails(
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
