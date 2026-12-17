import 'package:flutter/material.dart';

import 'src/theme/app_theme.dart';
import 'src/screens/edm/edm_ui.dart';
import 'src/screens/event_registration/registration_form.dart';

void main() {
  runApp(const RegistrationDemoApp());
}

class RegistrationDemoApp extends StatefulWidget {
  const RegistrationDemoApp({super.key});

  @override
  State<RegistrationDemoApp> createState() =>
      _RegistrationDemoAppState();
}

class _RegistrationDemoAppState
    extends State<RegistrationDemoApp> {

  final EdmDemoStore store = EdmDemoStore();

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Bloom Registration Demo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      home: EdmDiscoverPage(
        store: store,
        recommendedIds: const ['E001'],

        onRegister: (context, event) {

          if (event.registrationStatus !=
              'Registration open') {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Registration is currently unavailable.',
                ),
              ),
            );
            return;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  RegistrationFormPage(event: event),
            ),
          );
        },
      ),
    );
  }
}