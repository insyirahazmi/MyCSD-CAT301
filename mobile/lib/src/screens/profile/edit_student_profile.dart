import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditStudentProfilePage extends StatefulWidget {
  const EditStudentProfilePage({
    super.key,
    required this.student,
  });

  final Map<String, dynamic> student;

  @override
  State<EditStudentProfilePage> createState() =>
      _EditStudentProfilePageState();
}

class _EditStudentProfilePageState
    extends State<EditStudentProfilePage> {

  final supabase = Supabase.instance.client;

  late String selectedSchool;
  late int selectedYear;

  bool isSaving = false;

  // Same school options as the signup page.
  final schools = [
    'School of Computer Sciences',
    'School of Mathematical Sciences',
    'School of Physics',
    'School of Chemical Sciences',
    'School of Biological Sciences',
    'School of Educational Studies',
    'School of Management',
    'School of Social Sciences',
    'School of Humanities',
    'School of Communication',
    'School of the Arts',
    'School of Pharmaceutical Sciences',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    selectedSchool = widget.student['school'].toString();

    selectedYear = int.parse(
      widget.student['year_of_study'].toString(),
    );
  }

  Future<void> saveProfile() async {
    if (isSaving) return;

    final user = supabase.auth.currentUser;

    if (user == null ||
        user.id != widget.student['user_id']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in again.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // Only school and year of study can be updated.
      await supabase
          .from('student')
          .update({
            'school': selectedSchool,
            'year_of_study': selectedYear,
          })
          .eq('user_id', user.id)
          .select('user_id')
          .single();

      if (!mounted) return;

      // Return to profile and reload the information.
      Navigator.pop(context, true);

    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to update profile. Please try again.',
          ),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // Display student information without allowing changes.
  Widget readOnlyField(String label, String value) {
    return TextFormField(
      initialValue: value,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(
          Icons.lock_outline,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // Include previously saved school or year.
    final schoolOptions = {
      ...schools,
      widget.student['school'].toString(),
    }.toList();

    final originalYear = int.parse(
      widget.student['year_of_study'].toString(),
    );

    final yearOptions = {
      1, 2, 3, 4, originalYear,
    }.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 480,
            ),

            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [

                // Full name - read only
                readOnlyField(
                  'Full name',
                  widget.student['full_name'].toString(),
                ),

                const SizedBox(height: 16),

                // Matric number - read only
                readOnlyField(
                  'Matric number',
                  widget.student['matric_num'].toString(),
                ),

                const SizedBox(height: 16),

                // Student email - read only
                readOnlyField(
                  'Student email',
                  widget.student['student_email'].toString(),
                ),

                const SizedBox(height: 24),

                // School dropdown
                const Text('School'),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: selectedSchool,
                  isExpanded: true,

                  items: schoolOptions.map((school) {
                    return DropdownMenuItem(
                      value: school,
                      child: Text(
                        school,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),

                  onChanged: isSaving ? null : (value) {
                    if (value != null) {
                      setState(() {
                        selectedSchool = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 20),

                // Year of study dropdown
                const Text('Year of study'),

                const SizedBox(height: 8),

                DropdownButtonFormField<int>(
                  initialValue: selectedYear,

                  items: yearOptions.map((year) {
                    return DropdownMenuItem(
                      value: year,
                      child: Text('Year $year'),
                    );
                  }).toList(),

                  onChanged: isSaving ? null : (value) {
                    if (value != null) {
                      setState(() {
                        selectedYear = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 28),

                // Save button
                FilledButton(
                  onPressed: isSaving ? null : saveProfile,
                  child: Text(
                    isSaving
                        ? 'Saving...'
                        : 'Save changes',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}