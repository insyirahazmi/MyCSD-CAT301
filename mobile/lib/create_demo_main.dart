import 'package:flutter/material.dart';
import 'src/theme/app_theme.dart';
import 'src/screens/event_registration/registration_create.dart';
import 'src/screens/edm/edm_ui.dart';

void main() {
    final eventStore = EdmDemoStore();
    final selectedEvent = eventStore.events[1];
    runApp(
        MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: RegistrationCreatePage(
                event: selectedEvent
            ),
        ),
  
  );
}