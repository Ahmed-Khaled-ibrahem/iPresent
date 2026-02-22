import 'package:flutter/material.dart';

import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/relink_device.dart';
import 'screens/relink_device_verification.dart';
import 'screens/live_attendance_screen.dart';
import 'screens/role_selection_screen.dart';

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
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: const WelcomeScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/relink': (context) => const RelinkDeviceScreen(),
        '/relink_verify': (context) =>
            const RelinkDeviceVerificationScreen(),
        '/live': (context) => const LiveAttendanceScreen(),
        '/role': (context) => const RoleSelectionScreen(),
      },
    );
  }
}