import 'package:flutter/material.dart'; //import flutter tools
import '../../theme/app_theme.dart'; //import the theme of the app
import '../edm/edm_ui.dart';
import 'registration_models.dart';

class RegistrationCreatePage extends StatefulWidget{
    final EdmEvent event;
    static const List<String> fixedQuestions = [
        'Full Name',
        'Matric Number',
        'Student Email',
        'Phone Number',
        'School',
    ];
    const RegistrationCreatePage({
        super.key, //a constructor for the class help to load page
        required this.event, //the event that is passed to the page
    });

    @override
    State<RegistrationCreatePage> createState() => _RegistrationCreatePageState();
}

class _RegistrationCreatePageState extends State<RegistrationCreatePage> {
    final List<RegistrationQuestion> customQuestions = []; //list of custom questions that are added by the user
    void addQuestion({int? index}) { //? incdicate the variable can intger or null
        final questionController = TextEditingController( //allow to retrieve and manage text
            text: index == null
            ? '' : customQuestions[index].questionText,
        );

        QuestionType selectedType = index == null
            ? QuestionType.text
            : customQuestions[index].questionType;

        final List<TextEditingController> optionControllers = [
            TextEditingController(),
            TextEditingController(),
        ];
        showDialog(
            context: context,
            builder: (dialogContext){
                return StatefulBuilder(
                    builder: (context, setDialogState){
                        return AlertDialog(//define popup appearance and content
                            scrollable: true,
                            title: Text(
                                index == null
                                    ? 'Add Custom Question'
                                    : 'Edit Custom Question',
                            ),

                    content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            TextField(
                                controller: questionController,
                                decoration: const InputDecoration(
                                    labelText: 'Question Text',
                                    hintText: 'Enter your question here',
                                ),
                            ),

                            const SizedBox(height: 16),
                            DropdownButtonFormField<QuestionType>(
                                initialValue: selectedType,
                                decoration: const InputDecoration(
                                    labelText: 'Question Type',
                                ),
                                items: const [
                                    DropdownMenuItem(
                                        value: QuestionType.text,
                                        child: Text('Text Answer'),
                                    ),
                                    DropdownMenuItem(
                                        value: QuestionType.singleChoice,
                                        child: Text('Single Choice'),
                                    ),
                                ],
                                onChanged: (value){
                                    if(value != null){
                                        setDialogState((){
                                            selectedType = value;
                                        });
                                    }
                                },
                            ),
                            if (selectedType == QuestionType.singleChoice) ...[
                                const SizedBox(height: 16),

                                const Text(
                                    'Answer Options',
                                    style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    ),
                                ),
                                    ...List.generate(optionControllers.length, (optionIndex) {
                                    return Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: TextField(
                                        controller: optionControllers[optionIndex],
                                        decoration: InputDecoration(
                                            labelText: 'Option ${optionIndex + 1}',
                                        ),
                                        ),
                                    );
                                    }),

                                const SizedBox(height: 12),
                                TextButton.icon(
                                    onPressed: () {
                                        setDialogState(() {
                                            optionControllers.add(TextEditingController(),
                                            );
                                        });
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Option'),
                                )
                            ],
                        ],
                    ),
                    //button function
                    actions: [
                        TextButton(
                            onPressed: (){
                                Navigator.pop(dialogContext);//close the popup
                            },
                            child: const Text('Cancel'),
                        ),
                        FilledButton(
                            onPressed: (){
                                final question = questionController.text.trim();//get the text from the textfield and remove any leading or trailing whitespace
                                if(question.isEmpty){//check if the text is empty 
                                    return;
                                }

                                final newQuestion = RegistrationQuestion(
                                    questionText: question,//passin the parameter
                                    questionType: selectedType,
                                );

                                setState(() {
                                    if (index == null){
                                        customQuestions.add(newQuestion);//add the question to the list of custom questions
                                    } else {
                                        customQuestions[index] = newQuestion;//update the question at the specified index
                                    }
                                });
                                Navigator.pop(dialogContext);//close the popup
        
                            },
                            child: Text(index == null ? 'Add': 'Save'),
                        ),
                    ],
                );
            }, 
            );
            },
        ).whenComplete((){
            questionController.dispose();//dispose the controller when the dialog is closed to free up resources

            for (final controller in optionControllers){
                controller.dispose();
            }
        } );
    }
    @override   
    Widget build(BuildContext context){
        return Scaffold(
            appBar: AppBar(//the top bar of the page
                title: const Text('Create Event Registration Form'), //put the text inside the the appBar
            ),
            body: ListView(
                padding: const EdgeInsets.all(15),
                children: [
                    Container(
                        padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,//position of the text wheter it center left or right
                    children: [
                        const Text('CONFIGURING EVENT'),
                        Text( widget.event.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold,),),
                        SizedBox(height: 8),
                        Text(widget.event.organiser),
                        Text(
                            widget.event.fee == 0
                                ? 'Free Event'
                                : 'Paid Event - RM ${widget.event.fee.toStringAsFixed(2)}',//ternary operator to check if the event is free or paid
                        ),
                    ],
                ),
            ),

            const SizedBox(height: 24),
            const Text(
                'Standard Information',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                ),
            ),
            const SizedBox(height: 8),
            const Text( 
                'These fields are automtically included in the registration form.',
                style: TextStyle(
                    color: AppColors.muted,
                ),
            ),
            //list of fixed questions
            const SizedBox(height: 12),
            Container(
                decoration: BoxDecoration(
                    color: AppColors.greenTint,
                    borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                    children: RegistrationCreatePage.fixedQuestions.map((question){
                        return ListTile(
                            leading: const Icon(Icons.check_circle_outline, color: AppColors.green,),
                            title: Text(question),
                            trailing: const Icon(Icons.lock_outline, color: AppColors.muted,),
                        );
                    }).toList(),
                ),
            ),
            //custom questions
            const SizedBox(height: 24),
            const Text(
                'Custom Questions',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                ),
            ),
            const SizedBox(height: 8),
            const Text(
                'Add additional questions that are required for your event.',
                style: TextStyle(
                    color: AppColors.muted,
                ),
            ),

            const SizedBox(height: 16),
            if(customQuestions.isEmpty)
                Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                        children: [
                            Icon(
                                Icons.quiz_outlined,
                                color: AppColors.green,
                                size: 40,
                            ),
                            SizedBox(height: 12),
                            Text('No custom questions added'),
                        ],
                    ),
                ),

            ...List.generate(customQuestions.length, (index){
                return ListTile(
                    leading: const Icon(Icons.help_outline),
                    title: Text(customQuestions[index].questionText),
                    subtitle: Text(
                        customQuestions[index].questionType == QuestionType.text
                            ? 'Text Answer'
                            : 'Single Choice',
                        style: const TextStyle(
                            color: AppColors.muted,
                        ),
                    ),
                    trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            IconButton(
                                icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.green,
                                ),
                                onPressed: (){
                                    addQuestion(index: index);
                                },
                            ),
                            IconButton(
                                icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                ),
                            onPressed: (){
                                setState((){
                                    customQuestions.removeAt(index);
                                });
                            },
                        ),
                    
                        ],
                        
                    ),
                );
            }),

            //custom question button
            const SizedBox(height: 12),
            OutlinedButton.icon(
                onPressed: addQuestion,
                icon: const Icon(Icons.add),
                label: const Text('Add Custom Question'),
            ),


        ],      
    ),
);   
    }

}