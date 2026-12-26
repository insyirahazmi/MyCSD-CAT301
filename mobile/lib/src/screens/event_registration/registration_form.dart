import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/app_theme.dart';
import '../edm/edm_ui.dart';
import 'registration_models.dart';
import 'registration_store.dart';
import 'registration_create.dart';

class RegistrationFormPage extends StatefulWidget {
  const RegistrationFormPage({
    super.key,
    required this.event,
  });

  final EdmEvent event;

  @override
  State<RegistrationFormPage> createState() =>
      _RegistrationFormPageState();
}

class _RegistrationFormPageState extends State<RegistrationFormPage> {
  final formKey = GlobalKey<FormState>();

  final Map<String, String> studentInformation = {};
  final Map<int, Object> answers = {};

  late final RegistrationFormDraft? savedForm;

  Uint8List? receiptBytes;
  String? receiptError;
  bool submitted = false;

  @override
  void initState() {
    super.initState();

    savedForm = RegistrationDraftStore.load(widget.event.id);
  }

  // Select payment receipt
  Future<void> pickReceipt() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        receiptBytes = bytes;
        receiptError = null;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to select payment receipt.'),
        ),
      );
    }
  }

  // Generate answer fields based on question type
  Widget buildAnswerField(RegistrationQuestion question, int index) {
    switch (question.questionType) {

      // Text answer
      case QuestionType.text:
        return TextFormField(
          decoration: const InputDecoration(
            hintText: 'Enter your answer',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (question.isRequired &&
                (value == null || value.trim().isEmpty)) {
              return 'Please answer this question.';
            }
            return null;
          },
          onSaved: (value) {
            answers[index] = value?.trim() ?? '';
          },
        );

      // Single-choice answer
      case QuestionType.singleChoice:
        return FormField<String>(
          validator: (value) {
            if (question.isRequired && value == null) {
              return 'Please select an option.';
            }
            return null;
          },
          onSaved: (value) {
            if (value != null) {
              answers[index] = value;
            }
          },
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...question.options.map((option) {
                  return RadioListTile<String>(
                    title: Text(option),
                    value: option,
                    groupValue: field.value,
                    onChanged: field.didChange,
                  );
                }),

                if (field.hasError)
                  Text(
                    field.errorText!,
                    style: const TextStyle(color: Colors.red),
                  ),
              ],
            );
          },
        );

      // Multiple-choice answer
      case QuestionType.multipleChoice:
        return FormField<List<String>>(
          initialValue: const [],
          validator: (value) {
            if (question.isRequired &&
                (value == null || value.isEmpty)) {
              return 'Please select at least one option.';
            }
            return null;
          },
          onSaved: (value) {
            answers[index] = List<String>.of(value ?? []);
          },
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...question.options.map((option) {
                  return CheckboxListTile(
                    title: Text(option),
                    value: field.value?.contains(option) ?? false,
                    onChanged: (checked) {
                      final selected = List<String>.of(
                        field.value ?? [],
                      );

                      if (checked == true) {
                        selected.add(option);
                      } else {
                        selected.remove(option);
                      }

                      field.didChange(selected);
                    },
                  );
                }),

                if (field.hasError)
                  Text(
                    field.errorText!,
                    style: const TextStyle(color: Colors.red),
                  ),
              ],
            );
          },
        );
    }
  }

  // Validate and submit registration
  void checkRegistration() {
    if (submitted) return;

    final isValid = formKey.currentState!.validate();

    final needsReceipt =
        widget.event.fee > 0 && receiptBytes == null;

    setState(() {
      receiptError = needsReceipt
          ? 'Please upload your payment receipt.'
          : null;
    });

    // Check required fields and payment receipt
    if (!isValid || needsReceipt) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please complete all required fields.',
          ),
        ),
      );
      return;
    }

    answers.clear();
    studentInformation.clear();

    formKey.currentState!.save();

    // Create registration record
    final registration = StudentEventRegistration(
      eventId: widget.event.id,
      studentInformation: Map.of(studentInformation),
      questions: List.of(savedForm!.customQuestions),
      answers: Map.of(answers),
      receiptBytes: widget.event.fee > 0 ? receiptBytes : null,
      submittedAt: DateTime.now(),
      status: widget.event.fee > 0
          ? EventRegistrationStatus.pendingPayment
          : EventRegistrationStatus.confirmed,
    );

    // Save registration
    final success = RegistrationSubmissionStore.submit(
      registration,
    );

    // Prevent duplicate registration
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You have already registered for this event.',
          ),
        ),
      );
      return;
    }

    setState(() {
      submitted = true;
    });

    // Display registration status
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.event.fee > 0
              ? 'Registration submitted. Pending payment verification.'
              : 'Registration confirmed successfully.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;

    // Check event and form availability
    if (event.registrationStatus != 'Registration open' ||
        savedForm == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Event Registration'),
        ),
        body: const Center(
          child: Text('Registration form is unavailable.'),
        ),
      );
    }

    final questions = savedForm!.customQuestions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Registration'),
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // Event information
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.greenTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(event.organiser),

                    const SizedBox(height: 8),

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

              // Standard student information
              const Text(
                'Student Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              ...RegistrationCreatePage.fixedQuestions.map((field) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: '$field *',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your $field.';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      studentInformation[field] = value!.trim();
                    },
                  ),
                );
              }),

              // Custom question heading
              if (questions.isNotEmpty) ...[
                const SizedBox(height: 24),

                const Text(
                  'Additional Questions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),
              ],

              // Display custom questions dynamically
              ...List.generate(questions.length, (index) {
                final question = questions[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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

                      buildAnswerField(question, index),
                    ],
                  ),
                );
              }),

              // Payment section for paid events only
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

                // Display organiser's payment QR code
                if (savedForm!.paymentQrBytes != null)
                  Image.memory(
                    savedForm!.paymentQrBytes!,
                    height: 200,
                    fit: BoxFit.contain,
                  ),

                const SizedBox(height: 24),

                // Payment receipt heading
                const Text(
                  'Payment Receipt *',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Complete your payment and upload your payment receipt for verification.',
                ),

                const SizedBox(height: 12),

                // Display selected payment receipt
                if (receiptBytes != null)
                  Image.memory(
                    receiptBytes!,
                    height: 220,
                    fit: BoxFit.contain,
                  ),

                const SizedBox(height: 12),

                // Receipt selection button
                OutlinedButton.icon(
                  onPressed: submitted ? null : pickReceipt,
                  icon: const Icon(Icons.upload_file),
                  label: Text(
                    receiptBytes == null
                        ? 'Upload Payment Receipt'
                        : 'Change Payment Receipt',
                  ),
                ),

                // Receipt validation error
                if (receiptError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      receiptError!,
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ),
              ],

              const SizedBox(height: 24),

              // Submit registration button
              FilledButton(
                onPressed: submitted ? null : checkRegistration,
                child: Text(
                  submitted
                      ? 'Registration Submitted'
                      : 'Submit Registration (Demo)',
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
