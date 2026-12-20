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