import 'dart:typed_data';
import 'registration_models.dart';

class RegistrationFormDraft {
    final String eventId;
    final List<RegistrationQuestion> customQuestions;
    final Uint8List? paymentQrBytes;

    RegistrationFormDraft({
        required this.eventId,
        required this.customQuestions,
        this.paymentQrBytes,
    });
}

class RegistrationDraftStore {
    static final Map<String, RegistrationFormDraft> _forms = {};

    static void save(RegistrationFormDraft form) {
        _forms[form.eventId] = form;
    }

    static RegistrationFormDraft? load(String eventId) {
        return _forms[eventId];
    }
}

enum EventRegistrationStatus {
    pendingPayment,
    confirmed,
    rejected,
}

class StudentEventRegistration {
    final String eventId;
    final Map<String, String> studentInformation;
    final List<RegistrationQuestion> questions;
    final Map<int, Object> answers;
    final Uint8List? receiptBytes;
    final DateTime submittedAt;

    DateTime? verifiedAt;
    String? rejectReason;

    EventRegistrationStatus status;

    StudentEventRegistration({
        required this.eventId,
        required this.studentInformation,
        required this.questions,
        required this.answers,
        required this.submittedAt,
        this.verifiedAt,
        required this.status,
        this.receiptBytes,
        this.rejectReason,
    });
}

class RegistrationSubmissionStore {
    static final List<StudentEventRegistration> _registrations = [];

    static bool submit(StudentEventRegistration registration) {
        final alreadyRegistered = _registrations.any((existing) =>
            existing.eventId == registration.eventId &&
            existing.studentInformation['Matric Number']?.toUpperCase() ==
                registration.studentInformation['Matric Number']?.toUpperCase()
        );

        if (alreadyRegistered) {
            return false;
        }

        _registrations.add(registration);
        return true;
    }

    static List<StudentEventRegistration> getByEvent(String eventId) {
        return _registrations
            .where((registration) => registration.eventId == eventId)
            .toList();
    }

    static List<StudentEventRegistration> getByStudent(String matricNumber) {
      return _registrations.where((registration){
        return registration.studentInformation['Matric Number']
          ?.trim()
          .toUpperCase() == matricNumber.trim().toUpperCase();
      }).toList();
    }
}