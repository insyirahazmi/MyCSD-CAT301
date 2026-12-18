import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';

class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

  @override
  State<StudentProfilePage> createState() =>
      _StudentProfilePageState();
}

class _StudentProfilePageState
    extends State<StudentProfilePage> {
  final supabase = Supabase.instance.client;

  late Future<Map<String, dynamic>?> profileFuture;

  @override
  void initState() {
    super.initState();
    profileFuture = getStudentProfile();
  }

  // Retrieve the profile of the currently logged-in student.
  Future<Map<String, dynamic>?> getStudentProfile() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return null;
    }

    return await supabase
        .from('student')
        .select(
          'full_name, matric_num, student_email, school, year_of_study',
        )
        .eq('user_id', user.id)
        .maybeSingle();
  }

  void reloadProfile() {
    setState(() {
      profileFuture = getStudentProfile();
    });
  }

  Widget profileItem(
    IconData icon,
    String label,
    String value,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.green),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),

      body: FutureBuilder<Map<String, dynamic>?>(
        future: profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.hasError
                          ? 'Unable to load your profile.'
                          : 'Student profile not found. Please sign in.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton(
                      onPressed: reloadProfile,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final student = snapshot.data!;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 480,
              ),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(24),
                    ),

                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.yellow,
                          child: Icon(
                            Icons.person_outline,
                            size: 40,
                            color: AppColors.green,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Text(
                          student['full_name'].toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          student['matric_num'].toString(),
                          style: const TextStyle(
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Personal Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Card(
                    color: AppColors.white,
                    child: Column(
                      children: [
                        profileItem(
                          Icons.email_outlined,
                          'Student email',
                          student['student_email'].toString(),
                        ),

                        const Divider(height: 1),

                        profileItem(
                          Icons.school_outlined,
                          'School',
                          student['school'].toString(),
                        ),

                        const Divider(height: 1),

                        profileItem(
                          Icons.calendar_today_outlined,
                          'Year of study',
                          student['year_of_study'].toString(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}