import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../theme/app_theme.dart';
import 'signup.dart';
import 'forgot_password.dart';
import 'email_verification.dart';
import 'onboarding_survey.dart';
import '../edm/edm_ui.dart';
import '../../services/bookmark_service.dart';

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
  bool hasAttemptedLogin = false;

  // Display messages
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

  // ==========================================
  // SUPABASE LOGIN
  // ==========================================

  Future<void> login() async {
    if (isLoading) return;
    setState(() {
      hasAttemptedLogin = true;
    });

    if (!formKey.currentState!.validate()) {
      await showMessage(
        'Please enter a valid email address and your password.',
        title: 'Check your details',
        type: AuthFeedbackType.warning,
      );
      return;
    }

    final selectedStudent = isStudent;
    final enteredEmail = emailController.text.trim().toLowerCase();

    setState(() {
      isLoading = true;
    });

    bool signedIn = false;

    try {
      // Authenticate email and password
      final response = await supabase.auth.signInWithPassword(
        email: enteredEmail,
        password: passwordController.text,
      );

      final user = response.user;

      signedIn = response.session != null;

      if (user == null || response.session == null) {
        throw Exception('Login failed.');
      }

      // ======================================
      // STUDENT LOGIN
      // ======================================

      if (selectedStudent) {
        final student = await supabase
            .from('student')
            .select('user_id, full_name, survey_completed')
            .eq('user_id', user.id)
            .maybeSingle();

        if (!mounted) return;

        if (student == null) {
          await showMessage(
            'This account does not have a student profile. Please check the selected account type.',
            title: 'Student account required',
          );
          return;
        }

        // Check whether onboarding survey is completed
        if (student['survey_completed'] != true) {
          final completed = await Navigator.push<bool>(
            context,
            MaterialPageRoute<bool>(
              builder: (context) => const OnboardingSurveyPage(),
            ),
          );

          if (!mounted) return;

          // Do not enter homepage if survey is incomplete
          if (completed != true) {
            await showMessage(
              'Please complete your onboarding survey before entering the homepage.',
              title: 'Survey incomplete',
              type: AuthFeedbackType.warning,
            );
            return;
          }
        }

        // Retrieve the student's actual name
        final studentName = student['full_name'].toString();

        setState(() {
          hasAttemptedLogin = false;
        });

        final currentEmail = emailController.text;
        formKey.currentState?.reset();
        emailController.text = currentEmail;
        passwordController.clear();

        await showMessage(
          'Welcome back, $studentName!',
          title: 'Login successful',
          type: AuthFeedbackType.success,
          buttonText: 'Continue',
        );
        if (!mounted) return;

        // Open Module 1 student homepage
        await Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (context) => StudentHomePage(studentName: studentName),
          ),
        );
      }
      // ======================================
      // ORGANISER LOGIN
      // ======================================
      else {
        final organiser = await supabase
            .rpc('get_my_organiser_login_profile')
            .maybeSingle();

        if (!mounted) return;

        if (organiser == null) {
          await showMessage(
            'This account does not have an organiser profile. Please check the selected account type.',
            title: 'Organiser account required',
          );
          return;
        }

        passwordController.clear();

        final orgaName = organiser['orga_name'].toString();
        final verificationStatus = organiser['verification_status']
            ?.toString()
            .trim()
            .toLowerCase();

        if (verificationStatus == 'pending') {
          await showMessage(
            'Welcome, $orgaName. Your organiser account is awaiting administrator verification.',
            title: 'Pending verification',
            type: AuthFeedbackType.warning,
            buttonText: 'Continue',
          );
        } else {
          await showMessage(
            'Welcome back, $orgaName!',
            title: 'Login successful',
            type: AuthFeedbackType.success,
            buttonText: 'Continue',
          );
        }
        if (!mounted) return;

        // Open Module 1 organiser dashboard.
        // The existing dashboard/database controls remain responsible for access.
        await Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (context) => OrganiserHomePage(
              orgaId: user.id,
              orgaName: organiser['orga_name'].toString(),
            ),
          ),
        );
      }
    }
    // ======================================
    // HANDLE ERRORS
    // ======================================
    on AuthException catch (e) {
      if (!signedIn &&
          (e.code == 'email_not_confirmed' ||
              e.message.toLowerCase().contains('email not confirmed'))) {
        if (!mounted) return;

        // Resume a previously interrupted registration. The page allows
        // entry of an existing code or requesting a new one.
        final verified = await Navigator.push<bool>(
          context,
          MaterialPageRoute<bool>(
            builder: (_) => EmailVerificationPage(
              email: enteredEmail,
              codeAlreadySent: false,
            ),
          ),
        );

        if (!mounted) return;

        if (verified == true) {
          setState(() => hasAttemptedLogin = false);
          formKey.currentState?.reset();
          emailController.text = enteredEmail;
          passwordController.clear();

          await showMessage(
            'Your email has been verified. Please sign in to continue.',
            title: 'Email verified',
            type: AuthFeedbackType.success,
            buttonText: 'Sign in',
          );
        } else {
          await showMessage(
            'Please verify your email before signing in.',
            title: 'Email verification required',
            type: AuthFeedbackType.warning,
          );
        }
      } else {
        await showMessage(
          'Unable to sign in. Check your email and password and try again.',
          title: 'Login unsuccessful',
        );
      }
    } catch (e) {
      debugPrint('Login error: $e');

      await showMessage(
        'Login failed. Please check your connection and try again.',
        title: 'Login unsuccessful',
      );
    } finally {
      // Sign out after leaving either dashboard or stopping login early.
      if (signedIn) {
        try {
          await supabase.auth.signOut();
        } catch (e) {
          debugPrint('Sign-out error: $e');

          await showMessage(
            'Unable to sign out. Please try again.',
            title: 'Sign-out unsuccessful',
          );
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
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -45,
            right: -30,
            child: decorativeCircle(155, AppColors.yellow),
          ),

          Positioned(
            top: 150,
            right: 40,
            child: decorativeCircle(55, AppColors.pink),
          ),

          Positioned(
            bottom: -45,
            right: -20,
            child: decorativeCircle(130, AppColors.blue),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(28, 65, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius: BorderRadius.circular(18),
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
  // STUDENT / ORGANISER ROLE SELECTOR
  // ==========================================

  Widget roleButton(String label, bool student) {
    final selected = isStudent == student;

    return Expanded(
      child: GestureDetector(
        onTap: isLoading
            ? null
            : () {
                if (isStudent != student) {
                  setState(() {
                    isStudent = student;
                    emailController.clear();
                    passwordController.clear();
                    hidePassword = true;
                  });
                  formKey.currentState?.reset();
                }
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.green : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? AppColors.white : AppColors.ink,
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
        children: [roleButton('Student', true), roleButton('Organiser', false)],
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            buildRoleSelector(),

            const SizedBox(height: 20),

            Text(
              isStudent ? 'Student email' : 'Organiser email',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 8),

            // Email field
            TextFormField(
              controller: emailController,
              enabled: !isLoading,
              keyboardType: TextInputType.emailAddress,
              autovalidateMode: hasAttemptedLogin
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              decoration: InputDecoration(
                hintText: isStudent
                    ? 'username@student.usm.my'
                    : 'Enter organisation email',
              ),
              validator: (value) {
                final email = value?.trim().toLowerCase() ?? '';

                if (email.isEmpty) {
                  return 'Enter your email address';
                }

                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Enter a valid email address';
                }

                //if (isStudent && !email.endsWith('@student.usm.my')) {
                //  return 'Please use your USM student email';
                //}

                return null;
              },
            ),

            const SizedBox(height: 18),

            const Text(
              'Password',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 8),

            // Password field
            TextFormField(
              controller: passwordController,
              enabled: !isLoading,
              obscureText: hidePassword,
              autovalidateMode: hasAttemptedLogin
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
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
                          builder: (context) => const ForgotPasswordPage(),
                        ),
                      );
                    },
              child: const Text(
                'Forgot password?',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 45),

            // Create account
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'New here?',
                  style: TextStyle(color: AppColors.muted),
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
                                    SignupPage(isStudent: isStudent),
                              ),
                            );
                          },
                    child: const Text(
                      'Create an account',
                      style: TextStyle(fontWeight: FontWeight.w800),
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
  // MAIN LOGIN PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              child: Column(children: [buildHeader(), buildLoginForm()]),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================
// STUDENT HOMEPAGE
// ============================================

class StudentHomePage extends StatefulWidget {
  final String studentName;

  const StudentHomePage({super.key, required this.studentName});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  // Temporary event store from Module 1
  final store = EdmDemoStore();

  final BookmarkService _bookmarkService = BookmarkService();
  final Set<String> _updatingBookmarks = {};

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    try {
      final ids = await _bookmarkService.getBookmarkedEventIds();

      if (!mounted) return;

      store.setBookmarks(ids);
    } catch (e) {
      debugPrint('Failed to load bookmarks: $e');
    }
  }

  Future<void> _toggleBookmark(BuildContext context, EdmEvent event) async {
    if (!_updatingBookmarks.add(event.id)) return;

    try {
      final bookmarked = await _bookmarkService.toggleBookmark(event.id);

      if (!mounted) return;

      store.setBookmarkStatus(event.id, bookmarked);

      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(
          content: Text(
            bookmarked ? 'Event bookmarked successfully.' : 'Bookmark removed.',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Bookmark error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(this.context).showSnackBar(
        const SnackBar(content: Text('Unable to update bookmark.')),
      );
    } finally {
      _updatingBookmarks.remove(event.id);
    }
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  // Logout confirmation
  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true) {
      // Return to login page.
      // The login function then signs out from Supabase.
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'MyCSD Events',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded, color: AppColors.green),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // Module 1 student discovery page
      body: EdmDiscoverPage(
        store: store,
        studentName: widget.studentName,
        recommendedIds: const [],
        liveRecommendations: true,
        onBookmark: _toggleBookmark,
      ),
    );
  }
}

// ============================================
// ORGANISER HOMEPAGE
// ============================================

class OrganiserHomePage extends StatefulWidget {
  final String orgaId;
  final String orgaName;

  const OrganiserHomePage({
    super.key,
    required this.orgaId,
    required this.orgaName,
  });

  @override
  State<OrganiserHomePage> createState() => _OrganiserHomePageState();
}

class _OrganiserHomePageState extends State<OrganiserHomePage> {
  // Temporary event store from Module 1.
  final store = EdmDemoStore();

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EdmOrganizerPage(
      store: store,
      orgaId: widget.orgaId,
      organiser: widget.orgaName,
      liveProfile: true,
    );
  }
}
