import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';

class SignupPage extends StatefulWidget {
  final bool isStudent;

  const SignupPage({
    super.key,
    this.isStudent = true,
  });

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final supabase = Supabase.instance.client;
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final matricController = TextEditingController();
  final organisationController = TextEditingController();
  final registrationCodeController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? selectedSchool;
  String? selectedYear;

  final List<String> schools = [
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

  final List<String> years = [
    'Year 1',
    'Year 2',
    'Year 3',
    'Year 4',
  ];

  late bool isStudent;

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    isStudent = widget.isStudent;
  }

  @override
  void dispose() {
    nameController.dispose();
    matricController.dispose();
    organisationController.dispose();
    registrationCodeController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
}

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Create Auth account. The database trigger creates its profile.
  Future<void> signup() async {
    if (isLoading || !formKey.currentState!.validate()) return;

    final registeringStudent = isStudent;
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    final Map<String, dynamic> data = registeringStudent
        ? {
            'mycsd_signup_type': 'student',
            'full_name': nameController.text.trim(),
            'matric_num': matricController.text.trim(),
            'school': selectedSchool!,
            'year_of_study': int.parse(selectedYear!.split(' ').last),
          }
        : {
            'mycsd_signup_type': 'organiser',
            'orga_name': organisationController.text.trim(),
            'orga_registration_code': registrationCodeController.text.trim().toUpperCase(),
          };

    setState(() => isLoading = true);

    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: data,
      );

      if (response.session == null) {
        // Email confirmation can also hide whether an account exists.
        showMessage('If registration is available, check your email to confirm your account.');
      } else {
        // Login is still in test mode: return to the login screen.
        await supabase.auth.signOut();
        showMessage(registeringStudent
            ? 'Student account created. Please sign in.'
            : 'Organiser account created. Awaiting administrator verification.');
      }

      if (mounted) Navigator.pop(context);
    } on AuthException catch (e) {
      showMessage(e.message);
    } catch (e) {
      showMessage('Registration could not be completed. Please try signing in or check with your administrator.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Decorative circles
  Widget decorativeCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  // Green header
  Widget buildHeader() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(40),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -45,
            right: -30,
            child: decorativeCircle(
              155,
              AppColors.yellow,
            ),
          ),

          Positioned(
            top: 100,
            right: 35,
            child: decorativeCircle(
              45,
              AppColors.pink,
            ),
          ),

          Positioned(
            bottom: -50,
            right: -30,
            child: decorativeCircle(
              120,
              AppColors.blue,
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              28, 15, 28, 30,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  onPressed: isLoading ? null : () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.white,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Create your\naccount',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Start your campus journey with us.',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Student / Organiser button
  Widget roleButton(String label, bool student) {
    final selected = isStudent == student;

    return Expanded(
      child: GestureDetector(
        onTap: isLoading ? null : () {
          setState(() {
            isStudent = student;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.green
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected
                  ? AppColors.white
                  : AppColors.ink,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.greenTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          roleButton('Student', true),
          roleButton('Organiser', false),
        ],
      ),
    );
  }

  // Reusable form field
  Widget buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 8),

        TextFormField(
          controller: controller,
          enabled: !isLoading,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
          ),
        ),

        const SizedBox(height: 18),
      ],
    );
  }

  // Reusable dropdown field
  Widget buildDropdown({
    required String label,
    required String hint,
    required String? selectedValue,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 8),

        DropdownButtonFormField<String>(
          initialValue: selectedValue,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: hint,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: isLoading ? null : onChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select $label';
            }
            return null;
          },
        ),

        const SizedBox(height: 18),
      ],
    );
  }

  // Registration form
  Widget buildSignupForm() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            buildRoleSelector(),

            const SizedBox(height: 24),

            // Student registration fields
            if (isStudent) ...[
              buildField(
                label: 'Full name',
                hint: 'Enter your full name',
                controller: nameController,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your full name' : null,
              ),
              buildField(
                label: 'Matric number',
                hint: 'Enter your matric number',
                controller: matricController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your matric number' : null,
              ),
              buildDropdown(
                label: 'School',
                hint: 'Select your school',
                selectedValue: selectedSchool,
                items: schools,
                onChanged: (value) => setState(() => selectedSchool = value),
              ),
              buildDropdown(
                label: 'Year of study',
                hint: 'Select your year',
                selectedValue: selectedYear,
                items: years,
                onChanged: (value) => setState(() => selectedYear = value),
              ),
            ] else ...[
              // Organiser registration fields
              buildField(
                label: 'Organisation / Society name',
                hint: 'Enter organisation name',
                controller: organisationController,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your organisation name' : null,
              ),
              buildField(
                label: 'University registration code',
                hint: 'e.g. C1001',
                controller: registrationCodeController,
                validator: (value) {
                  if (value == null || !RegExp(r'^C[0-9]{4}$')
                      .hasMatch(value.trim().toUpperCase())) {
                    return 'Enter a code in the format C1234';
                  }
                  return null;
                },
              ),
              const Text(
                'Your account requires administrator verification.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
            ],

            // Email
            buildField(
              label: isStudent
                  ? 'Student email'
                  : 'Organiser email',
              hint: isStudent
                  ? 'matric@student.usm.my'
                  : 'Enter organisation email',
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(value.trim())) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),

            // Password
            buildField(
              label: 'Password',
              hint: 'At least 8 characters',
              controller: passwordController,
              obscureText: hidePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  hidePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.muted,
                ),
                onPressed: () {
                  setState(() {
                    hidePassword = !hidePassword;
                  });
                },
              ),
              validator: (value) {
                if (value == null || value.length < 8) {
                  return 'Password must have at least 8 characters';
                }
                return null;
              },
            ),

            // Confirm password
            buildField(
              label: 'Confirm password',
              hint: 'Re-enter your password',
              controller: confirmPasswordController,
              obscureText: hideConfirmPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  hideConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.muted,
                ),
                onPressed: () {
                  setState(() {
                    hideConfirmPassword =
                        !hideConfirmPassword;
                  });
                },
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Confirm your password';
                }

                if (value != passwordController.text) {
                  return 'Passwords do not match';
                }

                return null;
              },
            ),

            const SizedBox(height: 6),

            FilledButton(
              onPressed: isLoading ? null : signup,
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Create account'),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Flexible(
                  child: Text(
                    'Already have an account?',
                    style: TextStyle(
                      color: AppColors.muted,
                    ),
                  ),
                ),

                TextButton(
                  onPressed: isLoading ? null : () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Sign in',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 480,
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  buildHeader(),
                  buildSignupForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
