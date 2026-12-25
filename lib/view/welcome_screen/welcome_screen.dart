import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/profile.dart';
import '../../providers/profile.dart';
import '../../providers/remeber_me.dart';
import '../admin/home/admin_home_screen.dart';
import '../sign_in/re_link/relink_phone_screen.dart';
import '../sign_in/select_role/role_selection_screen.dart';
import '../student/navigation.dart';
import '../teacher/navigation.dart';
import '../../core/services/notification_service.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  Future<Profile?> readProfileFromFirebase(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('profiles')
        .doc(uid)
        .get();

    if (!doc.exists) {
      return null;
    }

    return Profile.fromFirebase(doc);
  }

  Future<void> checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    try {
      final rememberMe = await ref.read(rememberMeProvider.future);
      if (!mounted) return;

      if (!rememberMe) {
        _goToRoleSelection();
        return;
      }

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        _goToRoleSelection();
        return;
      }

      final profile = await readProfileFromFirebase(user.uid);
      if (!mounted) return;

      if (profile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile not completed\nAsk admin to complete it'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      ref.read(profileProvider.notifier).setProfile(profile);

      final phoneId = await readPhoneId();
      final phoneModel = await readPhoneModel();
      if (!mounted) return;

      if (phoneId == null) {
        return;
      }

      // Phone relink check
      if (profile.phoneId != null && phoneId != profile.phoneId) {
        _navigateToRelink(profile, user.uid, phoneId, phoneModel);
        return;
      }

      await NotificationService.getToken();
      if (!mounted) return;

      _goToHome(profile.role);
    } catch (e) {
      if (!mounted) return;
      _goToRoleSelection();
    }
  }

  void _navigateToRelink(
      Profile profile,
      String uid,
      String phoneId,
      String? phoneModel,
      ) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => RelinkPhoneScreen(
          oldPhoneModel: profile.phoneModel ?? '',
          lastTimeLinked: profile.lastTimeReLinked ?? DateTime.now(),
          currentPhoneModel: phoneModel ?? '',
          onConfirmRelink: () async {
            await uploadPhoneDataToFirebase(uid, phoneId, phoneModel);
          },
        ),
      ),
          (route) => false,
    );
  }

  void _goToRoleSelection() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
    );
  }

  Future uploadPhoneDataToFirebase(
      String uid,
      String phoneId,
      String? phoneModel,
      ) async {
    FirebaseFirestore.instance.collection('profiles').doc(uid).update({
      'phoneId': phoneId,
      'phoneModel': phoneModel,
      'lastTimeReLinked': Timestamp.fromDate(DateTime.now()),
    });
  }

  void _goToHome(UserRole role) {
    if (role == UserRole.student) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const StudentNavigation()),
        (route) => false,
      );
    }
    if (role == UserRole.instructor) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const TeacherNavigation()),
        (route) => false,
      );
    }
    if (role == UserRole.admin) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
        (route) => false,
      );
    }
  }

  Future<String?> readPhoneId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor;
    }
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    }
    return null;
  }

  Future<String?> readPhoneModel() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.model;
    }
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return "${androidInfo.brand} - ${androidInfo.model}";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5864D8), Color(0xFF4C4FB2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child:
            Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    /// Logo Circle
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/logo.png',
                        width: 100,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      "iPresent",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Princess Nourah University",
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                  ],
                )
                .animate()
                .slideY(
                  duration: Duration(seconds: 1),
                  begin: 0.2,
                  end: 0,
                  curve: Curves.easeInOut,
                )
                .fadeIn(duration: Duration(seconds: 2)),
      ),
    );
  }
}
