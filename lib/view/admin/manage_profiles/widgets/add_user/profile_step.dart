import 'package:material_ui/material_ui.dart';
import '../../../../../core/theme/light_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../../models/profile.dart';

class ProfileStep extends StatelessWidget {
  final TextEditingController firstNameCtrl;
  final TextEditingController lastNameCtrl;
  final TextEditingController uniIdCtrl;
  final UserRole selectedRole;
  final void Function(UserRole) onRoleChanged;

  const ProfileStep({
    super.key,
    required this.firstNameCtrl,
    required this.lastNameCtrl,
    required this.uniIdCtrl,
    required this.selectedRole,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LSectionHeader('Personal Information'),
        const SizedBox(height: 12),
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
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'University ID',
                controller: uniIdCtrl,
                prefixIcon: Icons.school_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const LSectionHeader('System Role'),
        const SizedBox(height: 12),
        Container(
          decoration: kLCard(),
          padding: const EdgeInsets.all(8),
          child: Row(
            children: UserRole.values.map((role) {
              final isSelected = selectedRole == role;
              final color = roleColor(role.name);
              return Expanded(
                child: GestureDetector(
                  onTap: () => onRoleChanged(role),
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
        ),
      ],
    );
  }
}
