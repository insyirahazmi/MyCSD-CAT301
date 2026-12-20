/*import 'package:flutter/material.dart';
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
                event: selectedEvent,
            ),
        ),
  
  );
}
*/
import 'package:flutter/material.dart';
import 'src/theme/app_theme.dart';
import 'src/screens/event_registration/registration_create.dart';
import 'src/screens/edm/edm_ui.dart';

void main() {
    final eventStore = EdmDemoStore();

    // Temporary paid event for testing
    final paidEvent = EdmEvent(
        id: 'REG-DEMO-001',
        orgaId: 'demo-organiser',
        organiser: 'Student Council',
        name: 'Campus Charity Workshop',
        description: 'A workshop for testing paid event registration.',
        core: 'Volunteerism',
        activity: 'Workshop',
        level: 'University',
        mode: 'Physical',
        venue: 'Dewan Utama',
        start: DateTime.now().add(const Duration(days: 7)),
        end: DateTime.now().add(const Duration(days: 7, hours: 3)),
        approvalCode: 'DEMO-PAID-001',
        status: published,
        fee: 10.0,
        registrationRequired: true,
        quota: 50,
        deadline: DateTime.now().add(const Duration(days: 6)),
    );

    // Switch between free and paid events
    const bool testPaidEvent = true;

    final selectedEvent = testPaidEvent
        ? paidEvent
        : eventStore.events[1];

    runApp(
        MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: RegistrationCreatePage(
                event: selectedEvent,
            ),
        ),
    );
}