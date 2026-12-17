
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';
import 'signup.dart';
import 'forgot_password.dart';
import 'onboarding_survey.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final supabase = Supabase.instance.client;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool isStudent = true;
  bool hidePassword = true;
  bool isLoading = false;

  // ==========================================
  // DISPLAY MESSAGE
  // ==========================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ==========================================
  // SUPABASE LOGIN
  // ==========================================

  Future<void> login() async {
    if (isLoading) return;
    if (!formKey.currentState!.validate()) return;

    final selectedStudent = isStudent;

    setState(() {
      isLoading = true;
    });

    bool signedIn = false;

    try {
      // 1. Authenticate email and password
      final response = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final user = response.user;

      signedIn = response.session != null;

      if (user == null || response.session == null) {
        throw Exception('Login failed.');
      }

      // ======================================
      // 2. STUDENT LOGIN
      // ======================================

      if (selectedStudent) {
        final student = await supabase
            .from('student')
            .select('user_id, full_name, survey_completed')
            .eq('user_id', user.id)
            .maybeSingle();

        if (!mounted) return;

        // Student profile does not exist
        if (student == null) {
          showMessage('Student account not found.');
        }

        // Student has not completed the survey
        else if (student['survey_completed'] == false) {
          final completed = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const OnboardingSurveyPage(),
            ),
          );

          if (!mounted) return;

          if (completed == true) {
            showMessage(
              'Survey completed successfully!',
            );
          } else {
            showMessage(
              'Please complete your onboarding survey.',
            );
          }
        }

        // Student has already completed the survey
        else {
          showMessage(
            'Welcome, ${student['full_name']}! '
            'You have completed your survey.',
          );

          // Student homepage navigation
          // will be added later.
        }
      }

      // ======================================
      // 3. ORGANISER LOGIN
      // ======================================

      else {
        final organiser = await supabase
            .from('organiser')
            .select('orga_id, orga_name')
            .eq('orga_id', user.id)
            .maybeSingle();

        if (!mounted) return;

        // Organiser profile does not exist
        if (organiser == null) {
          showMessage('Organiser account not found.');
        }

        // Organiser login successful
        else {
          showMessage(
            'Welcome, ${organiser['orga_name']}! '
            'Organiser login successful.',
          );

          // Verification status checking and
          // organiser navigation will be added later.
        }
      }
    }

    // ======================================
    // 4. HANDLE ERRORS
    // ======================================

    on AuthException catch (e) {
      showMessage(e.message);
    } catch (e) {
      debugPrint('Login error: $e');

      showMessage(
        'Login failed. Please try again.',
      );
    } finally {
      // Temporary sign out for testing.
      // This runs after the student returns
      // from the onboarding survey.
      if (signedIn) {
        try {
          await supabase.auth.signOut();
        } catch (e) {
          debugPrint('Sign-out error: $e');
        }
      }

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ==========================================
  // DECORATIVE CIRCLES
  // ==========================================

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

  // ==========================================
  // HEADER DESIGN
  // ==========================================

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
            top: 150,
            right: 40,
            child: decorativeCircle(
              55,
              AppColors.pink,
            ),
          ),

          Positioned(
            bottom: -45,
            right: -20,
            child: decorativeCircle(
              130,
              AppColors.blue,
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              28, 65, 28, 28,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius:
                        BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.event_available_rounded,
                    color: AppColors.green,
                    size: 32,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'MyCSD\nEvents',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Find events, track your points\n'
                  'and plan your semester in one\n'
                  'place.',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    height: 1.5,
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

  // ==========================================
  // STUDENT / ORGANISER BUTTON
  // ==========================================

  Widget roleButton(String label, bool student) {
    final selected = isStudent == student;

    return Expanded(
      child: GestureDetector(
        onTap: isLoading
            ? null
            : () {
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

  // ==========================================
  // LOGIN FORM
  // ==========================================

  Widget buildLoginForm() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            buildRoleSelector(),

            const SizedBox(height: 20),

            // Email label
            Text(
              isStudent
                  ? 'Student email'
                  : 'Organiser email',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            // Email field
            TextFormField(
              controller: emailController,
              enabled: !isLoading,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: isStudent
                    ? 'matric@student.usm.my'
                    : 'Enter organisation email',
              ),
              validator: (value) {
                if (value == null ||
                    !value.trim().contains('@')) {
                  return 'Enter a valid email address';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            // Password label
            const Text(
              'Password',
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            // Password field
            TextFormField(
              controller: passwordController,
              enabled: !isLoading,
              obscureText: hidePassword,
              decoration: InputDecoration(
                hintText: 'Enter your password',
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
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter your password';
                }

                return null;
              },
            ),

            const SizedBox(height: 20),

            // Sign in button
            FilledButton(
              onPressed: isLoading ? null : login,
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Sign in'),
            ),

            const SizedBox(height: 16),

            // Forgot password
            TextButton(
              onPressed: isLoading
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const ForgotPasswordPage(),
                        ),
                      );
                    },
              child: const Text(
                'Forgot password?',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(height: 45),

            // Create an account
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                const Text(
                  'New here?',
                  style: TextStyle(
                    color: AppColors.muted,
                  ),
                ),

                Flexible(
                  child: TextButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SignupPage(
                                  isStudent: isStudent,
                                ),
                              ),
                            );
                          },
                    child: const Text(
                      'Create an account',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                      ),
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

  // ==========================================
  // MAIN PAGE
  // ==========================================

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
                  buildLoginForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
