import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../edm/edm_ui.dart';
import 'registration_store.dart';


class RegistrationParticipantsPage extends StatefulWidget{
  final EdmEvent event;

  const RegistrationParticipantsPage({
    super.key,
    required this.event,
  });

  @override
  State <RegistrationParticipantsPage> createState() => _RegistrationParticipantsPageState();
}

class _RegistrationParticipantsPageState extends State<RegistrationParticipantsPage>{
  switch (status){
    case EventRegistrationStatus.pendingPayment:
      return 'Pending Payment Verification';
    
    case EventRegistrationStatus.confirmed:
      return 'Payment Confirmed';
    
    case EventRegistrationStatus.rejected:
      return 'Rejected';

  }
  @override
  Widget build(BuildContext context){
    final registrations = RegistrationSubmissionStore.getByEvent(widget.event.id);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Participants'),

      ),
      body: ListView(
        padding: const EdgeInsects.all(20),
        children:[
          Text(
            widget.event.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          Text('Total registration: ${registrations.length}',),

          const Text(
            'Registration List',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (registrations.isEmpty)
            const Center(
              child: Text('No Registrations Recorded'),
            ),

          ...registrations.mao((registartion){
            return Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.greenTint,
                  child: Icon (
                    
                  )
                )
              )
            )
          })
        ]
        child: Text(widget.event.name),
      ),
    );
  }
}