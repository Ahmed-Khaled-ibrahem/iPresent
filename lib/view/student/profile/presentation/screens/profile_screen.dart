import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/models/profile.dart';
import 'package:ipresent/providers/auto_attendance.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:ipresent/view/welcome_screen/welcome_screen.dart';
import 'package:ipresent/view/student/widgets/student_widgets.dart';
import 'package:ipresent/providers/groups_provider.dart';
import 'package:ipresent/view/time_table/time_table_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final autoAttendance = ref.watch(autoAttendanceProvider);
    // final universities = ref.watch(universitiesProvider.future);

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
                    _buildAccountSection(context, ref, profile),
                    const SizedBox(height: 20),
                    _buildSettingsSection(
                      context,
                      ref,
                      profile,
                      autoAttendance,
                    ),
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
                      'App Version 1.0.0',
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

  Widget _buildAccountSection(
    BuildContext context,
    WidgetRef ref,
    Profile profile,
  ) {
    if (profile.levelCode == null || profile.levelCode!.isEmpty) {
      return const SizedBox.shrink();
    }

    final groupAsync = ref.watch(groupStreamProvider(profile.levelCode!));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LSectionHeader('Academic Details'),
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
              groupAsync.when(
                data: (group) {
                  if (group == null) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('Level data not found'),
                    );
                  }
                  return Column(
                    children: [
                      // _divider,
                      // StudentInfoRow(
                      //   icon: Icons.school_rounded,
                      //   label: 'University',
                      //   value: group.universityName,
                      // ),
                      // _divider,
                      StudentInfoRow(
                        icon: Icons.menu_book_rounded,
                        label: 'Programme',
                        value: group.programme,
                      ),
                      _divider,
                      StudentInfoRow(
                        icon: Icons.layers_rounded,
                        label: 'Level',
                        value: group.level,
                      ),
                      _divider,
                      StudentInfoRow(
                        icon: Icons.workspace_premium_rounded,
                        label: 'Degree',
                        value: group.degree,
                      ),
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Error: $e'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsSection(
    BuildContext context,
    WidgetRef ref,
    Profile profile,
    AsyncValue<bool> autoAttendance,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LSectionHeader('Device & Attendance'),
        const SizedBox(height: 8),
        Container(
          decoration: kLCard(radius: 20),
          child: Column(
            children: [
              _SettingToggle(
                icon: Icons.bluetooth_rounded,
                title: 'Auto-Attendance',
                subtitle: 'Enable background tracking',
                value: autoAttendance.value ?? false,
                onChanged: (_) =>
                    ref.read(autoAttendanceProvider.notifier).toggle(),
              ),
              _divider,
              StudentInfoRow(
                icon: Icons.phone_android_rounded,
                label: 'Linked Device',
                value: profile.phoneModel ?? 'Not Linked',
              ),
              if (profile.lastTimeReLinked != null) ...[
                _divider,
                StudentInfoRow(
                  icon: Icons.history_rounded,
                  label: 'Last Synced',
                  value: profile.lastTimeReLinked!.toString().split('.')[0],
                ),
              ],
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
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                    ),
                  ],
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
                '${profile.firstName} ${profile.lastName}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                profile.universityId ?? '',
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

class _SettingToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        children: [
          lIconBox(icon, kPrimary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: kLTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: kLTextSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: kPrimary,
          ),
        ],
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
