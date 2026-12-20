import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../../theme/app_theme.dart';
import '../edm/edm_ui.dart';
import 'registration_models.dart';

class RegistrationPreviewPage extends StatelessWidget {
  final EdmEvent event;
  final List<String> fixedQuestions;
  final List<RegistrationQuestion> customQuestions;
  final Uint8List? paymentQrBytes;

  const RegistrationPreviewPage({
    super.key,
    required this.event,
    required this.fixedQuestions,
    required this.customQuestions,
    this.paymentQrBytes,
  });

  // Generate answer fields based on question type
  Widget buildAnswerField(RegistrationQuestion question) {
    switch (question.questionType) {
      // Text question
      case QuestionType.text:
        return TextFormField(
          readOnly: true,
          decoration: const InputDecoration(
            hintText: 'Enter your answer',
            border: OutlineInputBorder(),
          ),
        );

      // Single-choice question
      case QuestionType.singleChoice:
        return Column(
          children: question.options.map((option) {
            return ListTile(
              leading: const Icon(Icons.radio_button_unchecked),
              title: Text(option),
            );
          }).toList(),
        );

      // Multiple-choice question
      case QuestionType.multipleChoice:
        return Column(
          children: question.options.map((option) {
            return ListTile(
              leading: const Icon(Icons.check_box_outline_blank),
              title: Text(option),
            );
          }).toList(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registration Form Preview')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Event name
          Text(
            event.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),
          Text(
            event.fee == 0
                ? 'Free Event'
                : 'Registration Fee: RM ${event.fee.toStringAsFixed(2)}',
            style: const TextStyle(
                color: AppColors.green,
                fontWeight: FontWeight.w600,
            ),
          ),


          const SizedBox(height: 16),
          // Preview notice
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Preview mode. No registration will be submitted.',
            ),
          ),

          const SizedBox(height: 24),

          // Standard information heading
          const Text(
            'Student Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          // Loop through every standard question
          ...fixedQuestions.map((question) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextFormField(
                readOnly: true,
                decoration: InputDecoration(
                  labelText: '$question *',
                  border: const OutlineInputBorder(),
                ),
              ),
            );
          }),

          // Display heading only if custom questions exist
          if (customQuestions.isNotEmpty) ...[
            const SizedBox(height: 24),

            const Text(
              'Additional Questions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),
          ],

          // Loop through every custom question
          ...customQuestions.map((question) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question text and required indicator
                  Text(
                    question.isRequired
                        ? '${question.questionText} *'
                        : question.questionText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Generate the corresponding answer field
                  buildAnswerField(question),
                ],
              ),
            );
          }),

        if (event.fee > 0) ...[
            const SizedBox(height: 24),

            const Text(
                'Payment Information',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                ),
            ),

            const SizedBox(height: 12),

            Text(
                'Amount to pay: RM ${event.fee.toStringAsFixed(2)}',
            ),

            const SizedBox(height: 16),

            if (paymentQrBytes != null)
                Image.memory(
                    paymentQrBytes!,
                    height: 200,
                    fit: BoxFit.contain,
                )
            else
                const Text('No payment QR code provided.'),

            const SizedBox(height: 16),

            const Text(
                'Please upload your payment receipt for verification.',
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
                onPressed: null,
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload Payment Receipt'),
            ),
        ],
          const SizedBox(height: 24),

          const FilledButton(
            onPressed: null,
            child: Text('Submit Registration'),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
