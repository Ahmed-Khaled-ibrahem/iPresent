import 'package:flutter/foundation.dart';

void logApp(String? message) {
  final time = DateTime.now().toIso8601String().substring(11, 19);
  debugPrint('🟢 [APP][$time] $message');
}