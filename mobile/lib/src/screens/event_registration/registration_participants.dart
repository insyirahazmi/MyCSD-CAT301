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
  String statusLabel(EventRegistrationStatus status){
    switch (status){
      case EventRegistrationStatus.pendingPayment:
        return 'Pending Payment Verification';
      
      case EventRegistrationStatus.confirmed:
        return 'Payment Confirmed';
      
      case EventRegistrationStatus.rejected:
        return 'Rejected';
    }
  }

  String answerText(Object? answer){
    if (answer == null){
      return 'Not Answered';
    }
    if (answer is List){//store miultiple choice answer
      return answer.isEmpty
      ? 'Not Answered'
      : answer.join(', ');
    }
    final text = answer.toString();
    return text.trim().isEmpty
      ? 'Not Answered'
      : text;
  }
  //date and time formatting 
  String formatDateTime(DateTime dateTime){
    final date = dateTime.toLocal();

    return '${date.day}/${date.month}/${date.year}'', '
            '${date.hour.toString().padLeft(2,'0')}:'
            '${date.minute.toString().padLeft(2,'0')}';
  }
  void updatePaymentStatus(
    StudentEventRegistration registration,
    EventRegistrationStatus status, {
    String? rejectReason,
  }){
    if (widget.event.fee <= 0 || registration.status != EventRegistrationStatus.pendingPayment){
      return;
    }
    if (status == EventRegistrationStatus.confirmed && registration.receiptBytes == null){
      return;
    }
    if (status == EventRegistrationStatus.rejected && (rejectReason == null || rejectReason.trim().isEmpty)){
      return;
    }

    setState((){
      registration.status = status;

      registration.verifiedAt = 
        status == EventRegistrationStatus.confirmed
          ? DateTime.now()
          : null;
      
      registration.rejectReason = 
        status == EventRegistrationStatus.rejected
        ? rejectReason?.trim()
        : null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == EventRegistrationStatus.confirmed
            ? 'Payment Verified Successfully.'
            : 'Payment Rejected',
        ),
      ),
    );
  }
  Future<void> rejectPayment(
    StudentEventRegistration registration,
  ) async {
    final reasonFormKey = GlobalKey<FormState>();
    String reason = '';

    final result = await showDialog<String>(
      context: context,
      builder:(dialogContext){
        return AlertDialog(
          title: const Text('Reject Payment'),

          content: Form(
            key: reasonFormKey,
            child: TextFormField(
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason *',
                hintText: 'Rejection Details',
                border: OutlineInputBorder(),
              ),
              onChanged:(value) {reason = value;},
              validator: (value) {
                if (value==null || value.trim().isEmpty){
                  return 'Please enter rejection details';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: (){
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: (){
                if (reasonFormKey.currentState!.validate()){
                  Navigator.pop(dialogContext, reason.trim(),);
                }
              },
              child: const Text('Confirm Rejection'),
            ),
          ],
        );
      },
    );
    if (!mounted || result == null) return;
    updatePaymentStatus(
      registration,
      EventRegistrationStatus.rejected,
      rejectReason: result,
    );
  }
  void reviewRegistration(StudentEventRegistration registration){
    showDialog<void>(
      context: context,
      builder: (dialogContext){
        return AlertDialog(
          scrollable: true,
          title: const Text('Registration Details'),

          content: SizedBox(
            width:480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusLabel(registration.status),
                  style: const TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),
                Text(
                  'Submitted at: ${formatDateTime(registration.submittedAt)}',
                ),
                
                if (widget.event.fee>0)
                  Text(
                    'Payment Verified at: ${registration.verifiedAt == null
                      ? 'Not Verified'
                      : formatDateTime(registration.verifiedAt!)}',
                  ),
                
                if (registration.rejectReason != null) ...[
                  const SizedBox(height: 12),

                  Text(
                    'Rejection Reason: ${registration.rejectReason!}',
                    style: const TextStyle(color: Colors.red,),
                  ),
                ],

                const SizedBox(height: 20),
                const Text(
                  'Student Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),
                ...registration.studentInformation.entries.map(//retrieve standard question field and answer
                  (entry){
                    return ListTile(
                      title: Text(entry.key),
                      subtitle: Text(entry.value),
                    );
                  },
                ),
                
                if (registration.questions.isNotEmpty) ...[
                  const Divider(),

                  const Text(
                    'Additional Answers',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  ...List.generate(
                    registration.questions.length,
                    (index){
                      final question = registration.questions[index];//retriev coressponding student answer

                      return ListTile(
                        title: Text(question.questionText),
                        subtitle: Text(
                          answerText(
                            registration.answers[index],
                          ),
                        ),
                      );
                    },
                  ),
                ],
                if (widget.event.fee > 0)...[
                  const Divider(),

                  const Text(
                    'Payment Receipt',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),
                  Text(
                    'Expected amount: RM ${widget.event.fee.toStringAsFixed(2)}',
                  ),

                  const SizedBox(height: 12),
                  if(registration.receiptBytes != null)
                    Image.memory(
                      registration.receiptBytes!,
                      fit: BoxFit.contain,
                    )
                  else
                    const Text('No Payment Receipt Provoded'),
                ]
              ],
            ),
          ),

          actions:[
            TextButton(
              onPressed:(){
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),

            if (widget.event.fee > 0 && registration.status == EventRegistrationStatus.pendingPayment)...[
                TextButton(
                  onPressed:() {
                    Navigator.pop(dialogContext);
                    rejectPayment(registration);
                  },

                  child: const Text(
                      'Reject Payment',
                      style: TextStyle(
                        color: Colors.red,
                      ),
                  ),
                ),

                FilledButton(
                  onPressed: registration.receiptBytes == null 
                    ? null
                    : () {
                      Navigator.pop(dialogContext);
                      updatePaymentStatus(
                        registration,
                        EventRegistrationStatus.confirmed,
                      );
                  },
                  child: const Text('Confirm Payment'),
                  
                ),
            ],
          
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context){
    final registrations = RegistrationSubmissionStore.getByEvent(widget.event.id);
    final confirmedCount = registrations.where(
      (registration)=>registration.status == EventRegistrationStatus.confirmed,
    ).length;
    final pendingCount = registrations.where(
      (registration)=>registration.status == EventRegistrationStatus.pendingPayment,
    ).length;
    final rejectedCount = registrations.where(
      (registration)=>registration.status == EventRegistrationStatus.rejected,
    ).length;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Participants'),

      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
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
          const SizedBox(height: 8),
          Text('Confirmed: $confirmedCount'),
          Text('Pending Verification: $pendingCount'),
          Text('Rejected: $rejectedCount'),
          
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

          ...registrations.map((registration){
            return Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.greenTint,
                  child: Icon (
                    Icons.person_outline,
                    color: AppColors.green,

                  ),
                ),

                title: Text(
                  registration.studentInformation['Full Name']??'Uknown Student',
                ),

                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      registration.studentInformation['Matric Number']??'',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      statusLabel(registration.status),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),

                onTap:(){//open student card to see the details
                  reviewRegistration(registration);
                },
              ),
            );
          }),
        ],
        
      ),
    );
  }
}