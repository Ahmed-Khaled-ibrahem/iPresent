import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/view/welcome_screen/welcome_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'core/helpers/logs/log_app.dart';
import 'core/shared/app_error_widget.dart';
import 'core/services/notification_service.dart';
import 'firebase_options.dart';
import 'providers/notifications_provider.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      await NotificationService.initialize();
      await NotificationService.getToken(); // Initial token retrieval if possible
      // setting orientation
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      // Crashlytics
      FlutterError.onError = (FlutterErrorDetails details) {
        // FlutterError.dumpErrorToConsole(details);
      };

      ErrorWidget.builder = (FlutterErrorDetails details) {
        print(details);
        return const AppErrorWidget();
      };

      runApp(ProviderScope(child: IPresentApp()));
    },

    (error, stack) {
      logApp('@@@ Uncaught async error: $error');
      logApp(stack.toString());
    },
  );
}

class IPresentApp extends ConsumerWidget {
  const IPresentApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(localNotificationsHandlerProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'iPresent',
      theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
      initialRoute: '/',
      routes: {'/': (context) => const WelcomeScreen()},
    );
  }
}

