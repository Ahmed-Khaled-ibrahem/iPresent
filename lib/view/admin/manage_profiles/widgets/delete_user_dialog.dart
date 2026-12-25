import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme.dart';

class DeleteUserDialog extends StatelessWidget {
  const DeleteUserDialog({super.key});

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
              color: kAdminColor.withValues(alpha: 0.15),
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
            color: kAdminColor.withValues(alpha: 0.15),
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
