import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/core/widgets/widgets.dart';
import 'package:ipresent/models/profile.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:ipresent/view/welcome_screen/welcome_screen.dart';
import 'package:ipresent/view/student/widgets/student_widgets.dart';
import 'package:ipresent/view/time_table/time_table_screen.dart';

class TeacherProfileScreen extends ConsumerWidget {
  const TeacherProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: Column(
          children: [
            _ProfileHeader(profile: profile),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
                child: Column(
                  children: [
                    _buildDetailsSection(context, profile),
                    const SizedBox(height: 32),
                    LGradientButton(
                      label: 'Time Table',
                      icon: Icons.calendar_month_rounded,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TimeTableScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    LGradientButton(
                      label: 'Sign Out',
                      icon: Icons.logout_rounded,
                      onTap: () => _handleLogout(context),
                      overrideColor: kDanger,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'App Version 1.0.0 (Teacher)',
                      style: TextStyle(
                        color: kLTextSecondary.withValues(alpha: 0.5),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context, Profile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Instructor Profile'),
        const SizedBox(height: 8),
        Container(
          decoration: kLCard(radius: 20),
          child: Column(
            children: [
              StudentInfoRow(
                icon: Icons.email_rounded,
                label: 'Email Address',
                value: profile.email,
              ),
              _divider,
              StudentInfoRow(
                icon: Icons.badge_rounded,
                label: 'Instructor ID',
                value: profile.universityId ?? 'N/A',
              ),
              _divider,
              StudentInfoRow(
                icon: Icons.phone_android_rounded,
                label: 'Device Linked',
                value: profile.phoneModel ?? 'Not Linked',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget get _divider => Divider(
    height: 1,
    color: kLBorder.withValues(alpha: 0.5),
    indent: 56,
    endIndent: 16,
  );

  void _handleLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => const _LogoutDialog(),
    );
    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          (route) => false,
        );
      }
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  final Profile profile;

  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: kHeaderGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: kPrimary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 4,
                  ),
                ),
                child: Center(
                  child: Text(
                    (profile.firstName?[0] ?? '?').toUpperCase(),
                    style: const TextStyle(
                      color: kPrimary,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Dr. ${profile.firstName} ${profile.lastName}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Department of Computer Science',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutDialog extends StatelessWidget {
  const _LogoutDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kLSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Sign Out',
        style: TextStyle(color: kLTextPrimary, fontWeight: FontWeight.w800),
      ),
      content: const Text(
        'Are you sure you want to sign out from your account?',
        style: TextStyle(color: kLTextSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: kLTextSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        LGradientButton(
          label: 'Sign Out',
          width: 120,
          height: 40,
          onTap: () => Navigator.pop(context, true),
          overrideColor: kDanger,
        ),
      ],
    );
  }
}
