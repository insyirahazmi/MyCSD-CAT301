enum QuestionType { //enum is for defining a fixed set of possible values
    text,
    singleChoice,
    multipleChoice,
    
}

class RegistrationQuestion{
    final String questionText;
    final QuestionType questionType;
    final bool isRequired;
    final List<String> options; //for single choice questions, this will hold the possible options

    RegistrationQuestion({
        required this.questionText,
        this.questionType = QuestionType.text,
        this.isRequired = false,
        this.options = const [],
    });
}