
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mobile/src/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'config/firebase_config.dart';
import 'package:mobile/src/screens/auth/login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  // Initialise Firebase for browser testing.
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: FirebaseConfig.web,
    );

    debugPrint('Firebase initialized successfully!');
  }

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
