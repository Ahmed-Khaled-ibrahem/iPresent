import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/models/profile.dart';
import '../../../providers/profile.dart';
import '../../../providers/remeber_me.dart';
import '../../admin/home/admin_home_screen.dart';
import '../re_link/relink_phone_screen.dart';
import '../reset_password/reset_password.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool loading = false;
  final _emailController = TextEditingController();
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();

  void login() async {
    try {
      if (!checkInputs()) {
        return;
      }
      setState(() => loading = true);

      final String? email = await getUserEmail();
      if (email == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User not found'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => loading = false);
        return;
      }
      final User? user = await signIn(email, _passwordController.text.trim());

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid credentials'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => loading = false);
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logged in successfully'),
          backgroundColor: Colors.green,
        ),
      );
      final Profile? profile = await readProfileFromFirebase(user.uid);
      if (profile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('not completed profile\nask admin to complete it'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => loading = false);
        return;
      }
      ref.read(profileProvider.notifier).setProfile(profile);

      final phoneId = await readPhoneId();
      final phoneModel = await readPhoneModel();

      if (phoneId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Phone ID not found\nyou can no use the app on this device',
            ),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => loading = false);
        return;
      }

      if (phoneId != profile.phoneId && profile.phoneId != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => RelinkPhoneScreen(
              oldPhoneModel: profile.phoneModel ?? '',
              lastTimeLinked: profile.lastTimeReLinked ?? DateTime.now(),
              currentPhoneModel: phoneModel ?? '',
              onConfirmRelink: () async {
                uploadPhoneDataToFirebase(user.uid, phoneId, phoneModel);
              }
            ),
          ),
          (route) => false,
        );
        return;
      }

      if (profile.phoneId == null) {
        uploadPhoneDataToFirebase(user.uid, phoneId, phoneModel);
      }

      if (profile.role == UserRole.student) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
          (route) => false,
        );
      }
      if (profile.role == UserRole.admin) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
          (route) => false,
        );
      }
      if (profile.role == UserRole.instructor) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? ''), backgroundColor: Colors.red),
      );
      setState(() => loading = false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
      setState(() => loading = false);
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

  Future<User?> signIn(String email, String password) async {
    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  bool checkInputs() {
    if (_emailController.text.trim().isEmpty &&
        _idController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email or ID'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
    if (_passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your password'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
    if (_passwordController.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 6 characters'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return true;
  }

  Future<String?> getUserEmail() async {
    if (_emailController.text.trim().isNotEmpty) {
      return _emailController.text.trim();
    }
    return await readEmailFromFirestoreUsingId(_idController.text.trim());
  }

  Future<String?> readEmailFromFirestoreUsingId(String universityId) async {
    final query = await FirebaseFirestore.instance
        .collection('profiles')
        .where('universityId', isEqualTo: universityId)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      return null; // no user found
    }

    final data = query.docs.first.data();
    return data['email'] as String?;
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

  void uploadPhoneDataToFirebase(
    String uid,
    String phoneId,
    String? phoneModel,
  ) {
    FirebaseFirestore.instance.collection('profiles').doc(uid).update({
      'phoneId': phoneId,
      'phoneModel': phoneModel,
      'lastTimeReLinked': Timestamp.fromDate(DateTime.now()),
    });
  }

  @override
  Widget build(BuildContext context) {
    final rememberMe = ref.watch(rememberMeProvider);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF5864D8), Color(0xFF4C4FB2)],
            ),
          ),
          child: SafeArea(
            bottom: false,
            top: true,
            child: Column(
              children: [
                /// Logo
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset('assets/logo.png', width: 70, height: 70),
                ),
                const SizedBox(height: 10),
                const Text(
                  "iPresent",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Princess Nourah University",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 10),

                /// White Card
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(35),
                      ),
                    ),
                    child: loading
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox.square(
                                dimension: 100,
                                child: const CircularProgressIndicator(
                                  color: Color(0xFF5864D8),
                                  strokeWidth: 3,
                                  backgroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text("Signing you in ..."),
                            ],
                          )
                        : SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: const Text(
                                    "LOGIN",
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF5864D8),
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text("ID"),
                                const SizedBox(height: 8),
                                _buildInput("Enter your ID", _idController),
                                const SizedBox(height: 10),
                                const Text("Email"),
                                const SizedBox(height: 8),
                                _buildInput(
                                  "Enter your Email",
                                  _emailController,
                                ),
                                const SizedBox(height: 10),
                                const Text("Password"),
                                const SizedBox(height: 8),
                                _buildInput(
                                  "Enter your password",
                                  _passwordController,
                                  obscure: true,
                                ),
                                const SizedBox(height: 10),

                                /// Remember Me
                                Row(
                                  children: [
                                    rememberMe.when(
                                      data: (value) => Checkbox(
                                        value: value,
                                        onChanged: (value) {
                                          ref
                                              .read(rememberMeProvider.notifier)
                                              .setValue(value ?? false);
                                        },
                                      ),
                                      loading: () =>
                                          const CircularProgressIndicator(),
                                      error: (e, _) => const SizedBox(),
                                    ),

                                    const Text(
                                      "Remember me",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),

                                /// Sign In Button
                                GestureDetector(
                                  onTap: login,
                                  child: Container(
                                    width: double.infinity,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(30),
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF3A7BFF),
                                          Color(0xFF56C6FF),
                                        ],
                                      ),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        "Login",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 15),

                                Row(
                                  children: [
                                    SizedBox(width: 20),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const ResetPasswordScreen(),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        "Forgot password?",
                                        style: TextStyle(color: Colors.blue),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(
    String hint,
    TextEditingController? controller, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF2F2F2),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
