import 'package:flutter/material.dart';

import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/verify_email_screen.dart';
import 'screens/relink_device.dart';
import 'screens/relink_device_verification.dart';

void main() {
  runApp(const IPresentApp());
}

class IPresentApp extends StatelessWidget {
  const IPresentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'iPresent',
      theme: ThemeData(useMaterial3: true),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/verify': (context) => const VerifyEmailScreen(),

        '/relink': (context) => const RelinkDeviceScreen(),
        '/relink_verify': (context) => const RelinkDeviceVerificationScreen(),
      },
    );
  }
}
