import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';
import 'email_verification.dart';

// Shared pop-up design used by both signup.dart and login.dart.
enum AuthFeedbackType { success, warning, error }

Future<void> showAuthFeedback(
  BuildContext context, {
  required String title,
  required String message,
  AuthFeedbackType type = AuthFeedbackType.error,
  String buttonText = 'OK',
}) async {
  final Color color = switch (type) {
    AuthFeedbackType.success => AppColors.green,
    AuthFeedbackType.warning => Colors.orange.shade800,
    AuthFeedbackType.error => Colors.red.shade700,
  };
  final IconData icon = switch (type) {
    AuthFeedbackType.success => Icons.check_circle_outline_rounded,
    AuthFeedbackType.warning => Icons.info_outline_rounded,
    AuthFeedbackType.error => Icons.error_outline_rounded,
  };

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      icon: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(14),
        child: Icon(icon, color: color, size: 36),
      ),
      title: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: Text(message, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(buttonText),
        ),
      ],
    ),
  );
}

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
  final confirmPasswordFieldKey = GlobalKey<FormFieldState<String>>();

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

  // Evaluate the same requirements for the indicator and form validator.
  Map<String, bool> passwordRequirements(String password) {
    return {
      'At least 12 characters': password.length >= 12,
      'Uppercase and lowercase letters':
          RegExp(r'[A-Z]').hasMatch(password) &&
          RegExp(r'[a-z]').hasMatch(password),
      'At least one number': RegExp(r'[0-9]').hasMatch(password),
      'At least one special character':
          RegExp(r"""[!@#$%^&*()_+\-=\[\]{};'\\:"|<>?,./`~]""")
              .hasMatch(password),
    };
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password';
    }
    if (!passwordRequirements(value).values.every((passed) => passed)) {
      return 'Please meet all password requirements';
    }
    return null;
  }

  Widget buildPasswordStrength() {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: passwordController,
      builder: (context, value, child) {
        final requirements = passwordRequirements(value.text);
        final score = requirements.values.where((passed) => passed).length;
        final Color strengthColor = score == 4
            ? AppColors.green
            : score >= 3
                ? Colors.orange.shade800
                : Colors.red.shade700;

        final String strength = value.text.isEmpty
            ? 'Password requirements'
            : score == 4
                ? 'Meets password requirements'
                : score >= 3
                    ? 'Moderate password'
                    : 'Weak password';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: score / 4,
              color: strengthColor,
              backgroundColor: AppColors.greenTint,
              borderRadius: BorderRadius.circular(8),
              minHeight: 6,
            ),
            const SizedBox(height: 8),
            Text(
              strength,
              style: TextStyle(
                color: value.text.isEmpty
                    ? AppColors.muted
                    : strengthColor,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            ...requirements.entries.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(
                      item.value
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 16,
                      color: item.value
                          ? AppColors.green
                          : AppColors.muted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.key,
                        style: TextStyle(
                          fontSize: 12,
                          color: item.value
                              ? AppColors.green
                              : AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
        );
      },
    );
  }

  Future<void> showMessage(
    String message, {
    String title = 'Something went wrong',
    AuthFeedbackType type = AuthFeedbackType.error,
    String buttonText = 'OK',
  }) async {
    if (!mounted) return;
    await showAuthFeedback(
      context,
      title: title,
      message: message,
      type: type,
      buttonText: buttonText,
    );
  }

  // Create Auth account. The database trigger creates its profile.
  Future<void> signup() async {
    if (isLoading) return;
    if (!formKey.currentState!.validate()) {
      await showMessage(
        'Please correct the highlighted fields before creating your account.',
        title: 'Check your details',
        type: AuthFeedbackType.warning,
      );
      return;
    }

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

      bool emailVerified = false;

      if (response.session == null) {
        // Email confirmation is enabled: wait for OTP verification.
        // Do not enter onboarding or open a profile without a session.
        if (!mounted) return;

        final verified = await Navigator.push<bool>(
          context,
          MaterialPageRoute<bool>(
            builder: (_) => EmailVerificationPage(
              email: email,
              codeAlreadySent: true,
            ),
          ),
        );

        if (!mounted) return;

        if (verified != true) {
          await showMessage(
            'If your account was created, you can finish email verification '
            'when you try to sign in.',
            title: 'Email verification pending',
            type: AuthFeedbackType.warning,
            buttonText: 'Back to login',
          );

          if (mounted) Navigator.pop(context);
          return;
        }

        emailVerified = true;
      } else {
        // Compatibility with the existing test configuration while
        // Confirm email is OFF. Do not claim OTP verification here.
        await supabase.auth.signOut(scope: SignOutScope.local);
      }

      if (!mounted) return;

      if (registeringStudent) {
        await showMessage(
          emailVerified
              ? 'Your email has been verified. Please sign in to complete '
                  'your event preference survey.'
              : 'Your student account has been created. '
                  'Please sign in to continue.',
          title: 'Registration successful',
          type: AuthFeedbackType.success,
          buttonText: 'Continue',
        );
      } else {
        await showMessage(
          emailVerified
              ? 'Your email has been verified. Your organiser account '
                  'is awaiting administrator verification.'
              : 'Your organiser account has been created and is '
                  'awaiting administrator verification.',
          title: 'Pending verification',
          type: AuthFeedbackType.warning,
          buttonText: 'Continue',
        );
      }

      if (mounted) Navigator.pop(context);
    } on AuthException catch (_) {
      await showMessage(
        'We could not create your account. Check your details or try signing in if you already have an account.',
        title: 'Registration unsuccessful',
      );
    } catch (_) {
      await showMessage(
        'Registration could not be completed. Please try again or contact your administrator.',
        title: 'Registration unsuccessful',
      );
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
    Key? fieldKey,
    ValueChanged<String>? onChanged,
    AutovalidateMode autovalidateMode = AutovalidateMode.disabled,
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
          key: fieldKey,
          controller: controller,
          onChanged: onChanged,
          autovalidateMode: autovalidateMode,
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
                  ? 'Enter student email'
                  : 'Enter organisation email',
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value?.trim().toLowerCase() ?? '';

                if (email.isEmpty) {
                  return 'Enter your email address';
                }

                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(email)) {
                  return 'Enter a valid email address';
                }

                if (isStudent && !email.endsWith('@student.usm.my')) {
                  return 'Please use your USM student email';
                }

                return null;
              },
            ),

            // Password
            buildField(
              label: 'Password',
              hint: 'Create a strong password',
              controller: passwordController,
              obscureText: hidePassword,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onChanged: (_) {
                if (confirmPasswordController.text.isNotEmpty) {
                  confirmPasswordFieldKey.currentState?.validate();
                }
              },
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
              validator: validatePassword,
            ),

            buildPasswordStrength(),

            // Confirm password
            buildField(
              label: 'Confirm password',
              hint: 'Re-enter your password',
              controller: confirmPasswordController,
              obscureText: hideConfirmPassword,
              fieldKey: confirmPasswordFieldKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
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

            // Update the green confirmation as either password changes.
            AnimatedBuilder(
              animation: Listenable.merge([
                passwordController,
                confirmPasswordController,
              ]),
              builder: (context, child) {
                final password = passwordController.text;
                final confirmation = confirmPasswordController.text;
                if (confirmation.isEmpty || password != confirmation) {
                  return const SizedBox.shrink();
                }

                return const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppColors.green,
                        size: 16,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Passwords match',
                        style: TextStyle(
                          color: AppColors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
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
    return PopScope(
      canPop: !isLoading,
      child: Scaffold(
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
      ),
    );
  }
}