import 'package:flutter/material.dart';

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
      home: const Scaffold(
        body: Center(
          child: Text('iPresent App Started'),
        ),
      ),
    );
  }
}

