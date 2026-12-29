import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';
import 'reset_password.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() =>
      _ForgotPasswordPageState();
}

class _ForgotPasswordPageState
    extends State<ForgotPasswordPage> {
  final supabase = Supabase.instance.client;
  final emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> showError(String message) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.error_outline_rounded,
          color: Colors.red,
          size: 48,
        ),
        title: const Text('Unable to send code'),
        content: Text(
          message,
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> resetPassword() async {
    if (isLoading || !formKey.currentState!.validate()) {
      return;
    }

    final email = emailController.text.trim().toLowerCase();

    setState(() => isLoading = true);

    try {
      await supabase.auth.resetPasswordForEmail(email);

    } on AuthException {
      if (!mounted) return;

      setState(() => isLoading = false);

      await showError(
        'Unable to request a recovery code. '
        'Please wait a moment and try again.',
      );
      return;

    } catch (_) {
      if (!mounted) return;

      setState(() => isLoading = false);

      await showError(
        'Please check your internet connection and try again.',
      );
      return;
    }

    if (!mounted) return;
    setState(() => isLoading = false);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.mark_email_read_outlined,
          color: AppColors.green,
          size: 48,
        ),
        title: const Text('Check your email'),
        content: const Text(
          'If this email is linked to a registered account, '
          'you will receive a password recovery code.\n\n'
          'Please also check your junk or spam folder.',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ResetPasswordPage(
          email: email,
        ),
      ),
    );
  }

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
            child: decorativeCircle(155, AppColors.yellow),
          ),
          Positioned(
            top: 100,
            right: 35,
            child: decorativeCircle(50, AppColors.pink),
          ),
          Positioned(
            bottom: -50,
            right: -30,
            child: decorativeCircle(120, AppColors.blue),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 15, 28, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.lock_reset_rounded,
                    color: AppColors.green,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Forgot your\npassword?',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildResetForm() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Reset your password',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Enter your registered email address and '
              'we will send you a verification code.',
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Email address',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),

            TextFormField(
              controller: emailController,
              enabled: !isLoading,
              keyboardType: TextInputType.emailAddress,
              autovalidateMode:
                  AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                hintText: 'Enter your registered email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Enter your email address';
                }

                if (!RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(email)) {
                  return 'Enter a valid email address';
                }

                return null;
              },
            ),

            const SizedBox(height: 24),

            FilledButton(
              onPressed: isLoading ? null : resetPassword,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Send verification code'),
            ),

            const SizedBox(height: 20),

            TextButton.icon(
              onPressed: isLoading
                  ? null
                  : () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Back to sign in'),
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
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    buildHeader(),
                    buildResetForm(),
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