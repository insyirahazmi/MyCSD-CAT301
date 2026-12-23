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
import 'src/screens/event_registration/registration_form.dart';
import 'src/screens/event_registration/registration_participants.dart';
import 'src/screens/event_registration/registration_status.dart';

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
            home: Builder(
              builder: (context) {
                  return Scaffold(
                      appBar: AppBar(
                          title: const Text('Registration Demo'),
                      ),
                      body: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                  Text(selectedEvent.name),

                                  const SizedBox(height: 24),

                                  FilledButton(
                                      onPressed: () {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      RegistrationCreatePage(
                                                          event: selectedEvent,
                                                      ),
                                              ),
                                          );
                                      },
                                      child: const Text('Organiser Form Builder'),
                                  ),

                                  const SizedBox(height: 16),

                                  FilledButton(
                                      onPressed: () {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      RegistrationFormPage(
                                                          event: selectedEvent,
                                                      ),
                                              ),
                                          );
                                      },
                                      child: const Text('Test Student Registration'),
                                  ),

                                  const SizedBox(height:16),
                                  FilledButton(
                                    onPressed: (){
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => RegistrationParticipantsPage(event: selectedEvent,),
                                        ),
                                      );
                                    }, child: const Text ('Manage Participants'),
                                  ),

                                  const SizedBox(height: 12),

                                  OutlinedButton.icon(
                                    onPressed: (){
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => RegistrationStatusPage(matricNumber: '23304353', event: selectedEvent,),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.assignment_outlined),
                                    label: const Text('My Registrations'),
                                  ),
                             
                              ],

                          ),
                      ),
                  );
              },
          ),
        ),
    );
}