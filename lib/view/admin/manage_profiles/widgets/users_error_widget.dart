import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme.dart';

class UsersErrorWidget extends StatelessWidget {
  final String message;

  const UsersErrorWidget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kAdminColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kAdminColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: kAdminColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: kAdminColor, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
