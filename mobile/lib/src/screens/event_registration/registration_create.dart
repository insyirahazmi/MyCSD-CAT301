import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart'; //import flutter tools
import '../../theme/app_theme.dart'; //import the theme of the app
import '../edm/edm_ui.dart';
import 'registration_models.dart';
import 'registration_preview.dart';
import 'registration_store.dart';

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
    
    //add image for payment
    Uint8List? paymentQrBytes;
    Future<void> pickPaymentQr() async{
        final picker = ImagePicker();

    @override
    void initState() {
        super.initState();

        final savedForm = RegistrationDraftStore.load(
            widget.event.id,
        );

        if (savedForm != null) {
            customQuestions.addAll(savedForm.customQuestions);
            paymentQrBytes = savedForm.paymentQrBytes;
        }
    }

        try{
            final image = await picker.pickImage(
                source: ImageSource.gallery,
            );
            if(image == null) return;
            final bytes = await image.readAsBytes();
            if (!mounted) return;
            setState((){
                paymentQrBytes=bytes;
            });
        } catch (error){
            if(!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Unable to select QR code image.'),
                ),);
        }
    }
    
    void saveRegistrationForm() {
        // Paid events must have a payment QR code
        if (widget.event.fee > 0 && paymentQrBytes == null) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please upload a payment QR code.'),
                ),
            );
            return;
        }

        final form = RegistrationFormDraft(
            eventId: widget.event.id,
            customQuestions: List.of(customQuestions),
            paymentQrBytes: paymentQrBytes,
        );

        RegistrationDraftStore.save(form);

        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Registration form saved as draft.'),
            ),
        );
    }

    void addQuestion({int? index}) { //? incdicate the variable can intger or null
        final questionController = TextEditingController( //allow to retrieve and manage text
            text: index == null
            ? '' : customQuestions[index].questionText,
        );

        QuestionType selectedType = index == null
            ? QuestionType.text
            : customQuestions[index].questionType;

        bool isRequired = index == null
            ? false
            : customQuestions[index].isRequired;
        
        String? errorMessage;//?allow contains string or null value

        final List<TextEditingController> optionControllers = 
            index == null//adding new quetion by create two empty fields
                ? [
                    TextEditingController(),
                    TextEditingController(),
                ]
                : customQuestions[index].options.map((option){
                    return TextEditingController(text: option);//prefill each each option with its saved anwer
                }).toList();

            while (optionControllers.length < 2){//ensure there are always at least two option fields
                optionControllers.add(TextEditingController());
            }

        final List<TextEditingController> removedControllers = [];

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

                    content: SizedBox(
                        width: 420,
                        child: Column(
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

                                        DropdownMenuItem(
                                            value: QuestionType.multipleChoice,
                                            child: Text('Multiple Choice'),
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
                                if (selectedType != QuestionType.text) ...[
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
                                            child: Row(
                                                children:[
                                                    Expanded(
                                                        child: TextField(
                                                            controller: optionControllers[optionIndex],
                                                            decoration: InputDecoration(
                                                                labelText: 'Option ${optionIndex + 1}',
                                                            ),
                                                        ),
                                                    ),
                                                    IconButton(
                                                        icon: const Icon(
                                                            Icons.delete_outline, 
                                                            color: Colors.redAccent,),
                                                        onPressed: optionControllers.length >2 ? (){
                                                            setDialogState((){
                                                                removedControllers.add(optionControllers.removeAt(optionIndex));
                                                        
                                                            });
                                                        }:null,
                                                    ),
                                                ],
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

                                const SizedBox(height: 16),
                                CheckboxListTile(
                                    title: const Text ('Required Question'),
                                    value: isRequired,
                                    onChanged: (value){
                                        setDialogState((){
                                            isRequired = value ?? false;
                                        });
                                    },
                                ),

                                const SizedBox(height: 8),
                                Container(
                                    width: double.infinity,
                                    constraints: const BoxConstraints(
                                        minHeight: 44,
                                    ),
                                    child: Text(
                                        errorMessage ?? '',
                                        softWrap: true,
                                        style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 13,
                                        ),
                                    ),
                                ),
                        ],),
                    ),
                    //button function
                    actions: [
                        TextButton(
                            onPressed: (){
                                Navigator.pop(dialogContext);//close the popup
                            },
                            child: const Text('Cancel'),
                        ),
                        FilledButton(//saved button
                            onPressed: (){
                                final question = questionController.text.trim();//get the text from the textfield and remove any leading or trailing whitespace
                                if(question.isEmpty){//check if the text is empty 
                                    setDialogState((){
                                        errorMessage = 'Please enter a question.';//display error message if the text is empty
                                    });
                                    
                                    return;
                                }

                                final options = optionControllers
                                    .map((controller) => controller.text.trim())//retrieve text from ever controller and remove space
                                    .where((option) => option.isNotEmpty)//filters out empty option
                                    .toList();//convert result to a list
                                
                                if (selectedType != QuestionType.text && options.length < 2){//check if the question type is single choice and if there are less than 2 options
                                    setDialogState((){
                                        errorMessage = 'Please add at least 2 options for the answer questions.';
                                    }); 
                                    return;
                                }

                                if (selectedType != QuestionType.text && options.toSet().length != options.length){//check if there are duplicate options
                                    setDialogState((){
                                        errorMessage = 'Duplicate options are not allowed.';
                                    });
                                    return;
                                }

                                final newQuestion = RegistrationQuestion(
                                    questionText: question,//passin the parameter
                                    questionType: selectedType,
                                    isRequired: isRequired,
                                    options: selectedType != QuestionType.text
                                        ? options
                                        : [],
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
        ).whenComplete(() {
            Future.delayed(const Duration(milliseconds: 500), () {
                questionController.dispose();

                for (final controller in optionControllers) {
                controller.dispose();
                }

                for (final controller in removedControllers) {
                controller.dispose();
                }
            });
        });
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
                        switch (customQuestions[index].questionType){
                            QuestionType.text => 'Text Answer',
                            QuestionType.singleChoice => 'Single Choice',
                            QuestionType.multipleChoice => 'Multiple Choice',
                        },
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

            if (widget.event.fee > 0)...[
                const SizedBox(height: 24),
                const Text(
                    'Payment Configuration',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                    ),
                ),
                const SizedBox(height: 12),

                Text(
                    'Registartion Fee: RM ${widget.event.fee.toStringAsFixed(2)}',

                ),
                
                const SizedBox(height: 16),

                if(paymentQrBytes != null)
                    Image.memory(
                        paymentQrBytes!,
                        height: 200,
                        fit: BoxFit.contain,
                    ),
                
                OutlinedButton.icon(
                    onPressed: pickPaymentQr,
                    icon: const Icon(Icons.qr_code), 
                    label: Text(
                        paymentQrBytes == null
                            ? 'Upload Payment QR COde'
                            : 'Change Payment QR Code',
                    ),
                ),
            ],

            const SizedBox(height: 16),
            OutlinedButton.icon(
                onPressed: (){
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => RegistrationPreviewPage(
                                event: widget.event,
                                fixedQuestions: RegistrationCreatePage.fixedQuestions,
                                customQuestions: List.of(customQuestions),
                                paymentQrBytes: paymentQrBytes,
                            ),
                        ),
                    );
                },
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('Preview Registration Form'),
            ),

            const SizedBox(height: 12),

            FilledButton.icon(
                onPressed: saveRegistrationForm,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Registration Form'),
            ),
            const SizedBox(height: 16),
                ],      
            ),
        );   
    }

}