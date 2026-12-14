
import 'package:flutter/material.dart';
import 'package:mobile/src/theme/app_theme.dart';
import 'package:mobile/src/screens/auth/login.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyCSD Event System',
      theme: AppTheme.lightTheme,
      home: const LoginPage(),
    );
  }
}
