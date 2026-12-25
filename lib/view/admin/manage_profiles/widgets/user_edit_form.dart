import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/light_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../models/profile.dart';
import 'group_selector_bottom_sheet.dart';

class UserEditForm extends StatelessWidget {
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

  const UserEditForm({
    super.key,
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
          const LSectionHeader('Personal Information'),
          const SizedBox(height: 8),
          Container(
            decoration: kLCard(),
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
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Level Code',
                        controller: levelCodeCtrl,
                        prefixIcon: Icons.layers_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () async {
                        final selectedId = await showModalBottomSheet<String>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) =>
                              const GroupSelectorBottomSheet(),
                        );
                        if (selectedId != null) {
                          levelCodeCtrl.text = selectedId;
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: kPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Select',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const LSectionHeader('System Role'),
          const SizedBox(height: 8),
          _RoleSelector(selected: selectedRole, onChanged: onRoleChanged),
          const SizedBox(height: 24),
          const LSectionHeader('Device Information'),
          const SizedBox(height: 8),
          Container(
            decoration: kLCard(),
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
          const SizedBox(height: 32),
          LGradientButton(
            label: 'Save Changes',
            icon: Icons.save_rounded,
            onTap: onSave,
            loading: saving,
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
      decoration: kLCard(),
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
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? color.withValues(alpha: 0.4)
                        : Colors.transparent,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      roleIcon(role.name),
                      color: isSelected
                          ? color
                          : kLTextSecondary.withValues(alpha: 0.6),
                      size: 24,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      role.name[0].toUpperCase() + role.name.substring(1),
                      style: TextStyle(
                        color: isSelected ? color : kLTextSecondary,
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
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
