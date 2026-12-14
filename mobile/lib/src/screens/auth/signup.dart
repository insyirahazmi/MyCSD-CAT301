
import 'package:flutter/material.dart';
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
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final organisationController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  late bool isStudent;

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    isStudent = widget.isStudent;
  }

  @override
  void dispose() {
    nameController.dispose();
    organisationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Temporary registration function
  void signup() {
    if (!formKey.currentState!.validate()) return;

    // Supabase authentication will be added later.

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isStudent
              ? 'Student form validated. Onboarding coming soon.'
              : 'Organiser form validated successfully.',
        ),
      ),
    );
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
                  onPressed: () {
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
        onTap: () {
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
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
          ),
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

            // Full name
            buildField(
              label: 'Full name',
              hint: 'Enter your full name',
              controller: nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your full name';
                }
                return null;
              },
            ),

            // Only displayed for organisers
            if (!isStudent)
              buildField(
                label: 'Organisation / Society name',
                hint: 'Enter organisation name',
                controller: organisationController,
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Enter your organisation name';
                  }
                  return null;
                },
              ),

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
              onPressed: signup,
              child: const Text('Create account'),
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
                  onPressed: () {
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
