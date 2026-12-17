import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';

import 'src/theme/app_theme.dart';
import 'src/screens/calendar/calendar_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  debugPrint('Module 3: Supabase initialized successfully!');

  runApp(const CalendarDemoApp());
}

class CalendarDemoApp extends StatelessWidget {
  const CalendarDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyCSD Calendar Demo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const CalendarPage(),
    );
  }
}
