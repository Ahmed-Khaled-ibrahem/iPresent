import 'package:flutter/material.dart';

import 'screens/welcome_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/login_screen.dart';
import 'screens/relink_device.dart';
import 'screens/relink_device_verification.dart';
import 'screens/home_screen.dart';
import 'screens/live_attendance_screen.dart';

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
        fontFamily: 'Roboto',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/role': (context) => const RoleSelectionScreen(),
        '/login': (context) => const LoginScreen(),
        '/relink': (context) => const RelinkDeviceScreen(),
        '/relink_verify': (context) =>
            const RelinkDeviceVerificationScreen(),
        '/home': (context) => const HomeScreen(),
        '/live': (context) => const LiveAttendanceScreen(),
      },
    );
  }
}