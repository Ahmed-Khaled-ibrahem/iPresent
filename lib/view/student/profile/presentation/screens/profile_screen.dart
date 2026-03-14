import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/models/profile.dart';
import 'package:ipresent/providers/university_provider.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../models/levels_models.dart';
import '../../../../../providers/auto_attendance.dart';
import '../../../../../providers/profile.dart';
import '../../../../welcome_screen/welcome_screen.dart';
import '../../../widgets/shared_widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final autoAttendance = ref.watch(autoAttendanceProvider);

    return Scaffold(
      body: Column(
        children: [
          Center(
            child: Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Profile',
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AppCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _Avatar(initials: profile!.firstName![0]),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.firstName ?? '',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  profile.universityId ?? '',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textHint,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _infoRows(profile, ref),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: GestureDetector(
                      onTap: () {
                        ref.read(autoAttendanceProvider.notifier).toggle();
                      },
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.bluetooth_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Bluetooth',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textHint,
                                      ),
                                    ),
                                    const Text(
                                      'Auto-attendance',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Builder(
                                builder: (context) {
                                  return autoAttendance.when(
                                    data: (data) {
                                      if (data) {
                                        return const StatusBadge(
                                          status: BadgeStatus.active,
                                        );
                                      }
                                      return StatusBadge(
                                        status: BadgeStatus.notActive,
                                      );
                                    },
                                    loading: () =>
                                        const CircularProgressIndicator(),
                                    error: (error, stackTrace) =>
                                        const SizedBox(),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1, color: AppColors.divider),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone_android_rounded,
                                size: 18,
                                color: AppColors.textHint,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Device Model',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textHint,
                                      ),
                                    ),
                                    Text(
                                      profile.phoneModel ?? 'Unknown Device',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1, color: AppColors.divider),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Icon(
                                Icons.timelapse,
                                size: 18,
                                color: AppColors.textHint,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Last Time Linked',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textHint,
                                      ),
                                    ),
                                    Text(
                                      profile.lastTimeReLinked
                                              ?.toIso8601String() ??
                                          'Unknown Device',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _logout(context);
                      },
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Sign Out'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.red,
                        side: const BorderSide(color: AppColors.redBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _LogoutDialog(),
    );
    if (confirmed != true) return;

    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => const WelcomeScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => false,
    );
  }

  Widget _infoRows(Profile profile, WidgetRef ref) {
    final universities = ref.watch(universitiesProvider);
    return universities.when(
      data: (data) {
        final uniInfo = getLevelInfo(profile.levelCode ?? '', data);
        final rows = [
          (Icons.email_outlined, 'Email', profile.email),
          (Icons.menu_book_outlined, 'Program', uniInfo['programme']),
          (Icons.bookmark_outline_rounded, 'Level', uniInfo['level']),
          (Icons.business_outlined, 'College', uniInfo['university']),
        ];
        return Column(
          children: rows
              .map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InfoRow(icon: r.$1, label: r.$2, value: r.$3 ?? ''),
                ),
              )
              .toList(),
        );
      },
      error: (error, stackTrace) {
        return const Text('Error');
      },
      loading: () {
        return const CircularProgressIndicator();
      },
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF64D2F5), AppColors.primary],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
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
      backgroundColor: _surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _dangerBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.logout_rounded, color: _danger, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            'Sign Out',
            style: TextStyle(
              color: _textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ],
      ),
      content: const Text(
        'Are you sure you want to sign out ?',
        style: TextStyle(color: _textSecondary, fontSize: 14, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel', style: TextStyle(color: _textSecondary)),
        ),
        Container(
          decoration: BoxDecoration(
            color: _dangerBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Sign Out',
              style: TextStyle(color: _danger, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Brand tokens (inline so this file is self-contained) ────────────────────
const _primary = Color(0xff4C5BD4);
const _primaryLight = Color(0xff6E7DE0);
const _bg = Color(0xffF4F6FF);
const _surface = Color(0xffFFFFFF);
const _surface2 = Color(0xffEEF0FB);
const _border = Color(0xffDDE0F5);
const _textPrimary = Color(0xff1A1F3C);
const _textSecondary = Color(0xff6B72A0);
const _danger = Color(0xffDC2626);
const _dangerBg = Color(0xffFEE2E2);

const _grad = LinearGradient(
  colors: [_primary, _primaryLight, Color(0xff8B97E8)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
