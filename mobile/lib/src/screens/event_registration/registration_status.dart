import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'registration_store.dart';
import '../edm/edm_ui.dart';

class RegistrationStatusPage extends StatefulWidget {
  final String matricNumber;
  final EdmEvent event;

  const RegistrationStatusPage({
    super.key,
    required this.matricNumber,
    required this.event,
  });

  @override
  State<RegistrationStatusPage> createState() =>
      _RegistrationStatusPageState();
}

class _RegistrationStatusPageState
    extends State<RegistrationStatusPage> {
  
  String statusLabel(EventRegistrationStatus status){
    switch (status){
      case EventRegistrationStatus.pendingPayment: return 'Pending Payment Verification';
      case EventRegistrationStatus.confirmed: return 'Confirmed';
      case EventRegistrationStatus.rejected: return 'Payment Rejected';
    }
  }

  Color statusColor(EventRegistrationStatus status){
    switch (status){
      case EventRegistrationStatus.pendingPayment: return AppColors.yellow;
      case EventRegistrationStatus.confirmed: return const Color.fromARGB(255, 171, 249, 204);
      case EventRegistrationStatus.rejected: return AppColors.pink;
    }
  }

  String formatDateTime (DateTime dateTime){
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/${local.year}, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final registrations = RegistrationSubmissionStore.getByStudent(
      widget.matricNumber,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Registrations'),
      ),
      body: registrations.isEmpty 
          ? const Center(
              child: Text('No Registration Recorded'),
          )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: registrations.length,
              itemBuilder: (context, index) {
                final registration = registrations[index];

                return Card (
                  margin: const EdgeInsets.only(bottom: 16),
                  color: statusColor(registration.status),
                  child: ListTile(
                    title: Text(
                      registration.eventId == widget.event.id
                       ? widget.event.name
                       : registration.eventId,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      statusLabel(registration.status),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                );
              },
          ),
    );
  }
}