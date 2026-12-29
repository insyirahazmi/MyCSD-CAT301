import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../edm/edm_ui.dart';

class RegistrationFormPage extends StatelessWidget {
  const RegistrationFormPage({
    super.key,
    required this.event,
  });

  final EdmEvent event;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Registration'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.greenTint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Register for',
                  style: TextStyle(
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  event.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(event.organiser),
                const SizedBox(height: 12),
                Text(
                  event.fee == 0
                      ? 'Free Event'
                      : 'RM ${event.fee.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Student Information',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Registration form will be added here.',
          ),
        ],
      ),
    );
  }
}