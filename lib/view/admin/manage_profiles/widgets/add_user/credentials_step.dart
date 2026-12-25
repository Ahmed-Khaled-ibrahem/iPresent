import 'package:material_ui/material_ui.dart';
import '../../../../../core/theme/light_theme.dart';
import '../../../../../core/widgets/widgets.dart';

class CredentialsStep extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final TextEditingController confirmPasswordCtrl;
  final bool showPassword;
  final bool showConfirm;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirm;

  const CredentialsStep({
    super.key,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.confirmPasswordCtrl,
    required this.showPassword,
    required this.showConfirm,
    required this.onTogglePassword,
    required this.onToggleConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LSectionHeader('Login Credentials'),
        const SizedBox(height: 12),
        Container(
          decoration: kLCard(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AppTextField(
                label: 'Email Address',
                controller: emailCtrl,
                prefixIcon: Icons.email_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v?.isEmpty == true) return 'Email required';
                  if (!v!.contains('@')) return 'Invalid email';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Password',
                controller: passwordCtrl,
                obscureText: !showPassword,
                prefixIcon: Icons.lock_rounded,
                validator: (v) {
                  if (v?.isEmpty == true) return 'Password required';
                  if (v!.length < 6) return 'Minimum 6 characters';
                  return null;
                },
                suffixIcon: GestureDetector(
                  onTap: onTogglePassword,
                  child: Icon(
                    showPassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: kLTextSecondary,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Confirm Password',
                controller: confirmPasswordCtrl,
                obscureText: !showConfirm,
                prefixIcon: Icons.lock_outline_rounded,
                validator: (v) {
                  if (v != passwordCtrl.text) return 'Passwords do not match';
                  return null;
                },
                suffixIcon: GestureDetector(
                  onTap: onToggleConfirm,
                  child: Icon(
                    showConfirm
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: kLTextSecondary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
