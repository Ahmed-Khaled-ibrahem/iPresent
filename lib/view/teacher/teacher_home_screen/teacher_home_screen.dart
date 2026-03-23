import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/light_theme.dart';
import '../../welcome_screen/welcome_screen.dart';

class TeacherHomeScreen extends ConsumerStatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  ConsumerState<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends ConsumerState<TeacherHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Teacher Home'),
        actions: [
          ElevatedButton(
            onPressed: () => _handleLogout(context),
            child: Text('Logout'),
          ),
        ],
      ),
      body: Center(child: Text('Welcome to the teacher home screen')),
    );
  }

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
