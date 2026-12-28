import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';

class ResetPasswordPage extends StatefulWidget {
  final String email;

  const ResetPasswordPage({
    super.key,
    required this.email,
  });

  @override
  State<ResetPasswordPage> createState() =>
      _ResetPasswordPageState();
}

class _ResetPasswordPageState
    extends State<ResetPasswordPage> {
  final supabase = Supabase.instance.client;

  final formKey = GlobalKey<FormState>();
  final confirmKey = GlobalKey<FormFieldState<String>>();

  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isSaving = false;

  String? recoveryUserId;
  bool passwordUpdated = false;
  bool cleanupPending = false;

  // Password strength requirements
  Map<String, bool> get passwordRules {
    final password = passwordController.text;

    return {
      'At least 12 characters':
          password.length >= 12,

      'Uppercase and lowercase letters':
          RegExp(r'[A-Z]').hasMatch(password) &&
          RegExp(r'[a-z]').hasMatch(password),

      'At least one number':
          RegExp(r'[0-9]').hasMatch(password),

      'At least one special character':
          RegExp(r'[^A-Za-z0-9\s]').hasMatch(password),
    };
  }

  bool get isStrongPassword =>
      passwordRules.values.every((value) => value);

  bool get passwordsMatch =>
      confirmPasswordController.text.isNotEmpty &&
      passwordController.text ==
          confirmPasswordController.text;

  @override
  void dispose() {
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Success and error pop-up
  Future<void> showMessage({
    required String title,
    required String message,
    bool success = false,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: success
                  ? AppColors.green.withAlpha(25)
                  : Colors.red.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(
              success
                  ? Icons.check_circle_outline_rounded
                  : Icons.error_outline_rounded,
              color: success
                  ? AppColors.green
                  : Colors.red,
              size: 42,
            ),
          ),
          title: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(
                success ? 'Back to login' : 'OK',
              ),
            ),
          ],
        );
      },
    );
  }

  // Reset password using Supabase recovery OTP
  Future<void> resetPassword() async {
    if (isSaving) return;

    if (recoveryUserId == null &&
        !formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isSaving = true;
    });

    if (recoveryUserId == null) {
      try {
        // Step 1: Verify the OTP
        final response = await supabase.auth.verifyOTP(
          email: widget.email,
          token: otpController.text.trim(),
          type: OtpType.recovery,
        );

        final session = response.session;

        if (session == null) {
          throw StateError(
            'Recovery session unavailable',
          );
        }

        recoveryUserId = session.user.id;

        // Ensure the verified account is the account
        // receiving the new password.
        if (supabase.auth.currentUser?.id !=
            recoveryUserId) {
          throw StateError(
            'Recovery account has changed',
          );
        }

        // Step 2: Update the verified user's password
        await supabase.auth.updateUser(
          UserAttributes(
            password: passwordController.text,
          ),
        );

        passwordUpdated = true;

      } catch (_) {
        if (recoveryUserId == null) {
          if (!mounted) return;

          setState(() {
            isSaving = false;
          });

          await showMessage(
            title: 'Verification unsuccessful',
            message:
                'The verification code may be invalid '
                'or expired. Please check your code '
                'or request a new one.',
          );

          return;
        }
      }
    }

    // Step 3: Close the temporary recovery session
    try {
      if (supabase.auth.currentUser?.id ==
          recoveryUserId) {
        await supabase.auth.signOut(
          scope: SignOutScope.local,
        );
      }
    } catch (_) {
      // Check whether the recovery session
      // remains active below.
    }

    if (!mounted) return;

    setState(() {
      isSaving = false;

      cleanupPending =
          supabase.auth.currentUser?.id ==
              recoveryUserId;
    });

    if (cleanupPending) {
      await showMessage(
        title: 'Sign-out incomplete',
        message:
            'Please tap Finish recovery to retry.',
      );

      return;
    }

    // Step 4: Show result and return to login
    if (passwordUpdated) {
      await showMessage(
        title: 'Password reset successful',
        message:
            'Your password has been updated successfully. '
            'Please sign in using your new password.',
        success: true,
      );

      if (!mounted) return;

      Navigator.of(context).popUntil(
        (route) => route.isFirst,
      );
    } else {
      await showMessage(
        title: 'Password reset unsuccessful',
        message:
            'Unable to update your password. '
            'Please request a new verification code.',
      );

      if (!mounted) return;

      Navigator.pop(context);
    }
  }

  // Decorative circles
  Widget decorativeCircle(
    double size,
    Color color,
  ) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  // Green Campus Bloom header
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
              50,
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
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  onPressed: isSaving || cleanupPending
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
                    borderRadius:
                        BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.green,
                    size: 32,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Create a new\npassword.',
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

  // Live password strength indicator
  Widget buildPasswordRequirements() {
    final rules = passwordRules;

    final completed = rules.values
        .where((value) => value)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: completed / rules.length,
          minHeight: 6,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: Colors.grey.shade200,
          color: isStrongPassword
              ? AppColors.green
              : Colors.orange,
        ),

        const SizedBox(height: 10),

        Text(
          isStrongPassword
              ? 'Meets password requirements'
              : 'Password requirements',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isStrongPassword
                ? AppColors.green
                : AppColors.muted,
          ),
        ),

        const SizedBox(height: 10),

        for (final rule in rules.entries)
          Padding(
            padding: const EdgeInsets.only(
              bottom: 7,
            ),
            child: Row(
              children: [
                Icon(
                  rule.value
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: rule.value
                      ? AppColors.green
                      : AppColors.muted,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    rule.key,
                    style: TextStyle(
                      fontSize: 13,
                      color: rule.value
                          ? AppColors.green
                          : AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Reset password form
  Widget buildResetForm() {
    final fieldsEnabled =
        !isSaving && recoveryUserId == null;

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Reset password',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Enter the verification code sent to:',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.muted,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              widget.email,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.green,
              ),
            ),

            const SizedBox(height: 24),

            // OTP input
            const Text(
              'Verification code',
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            TextFormField(
              controller: otpController,
              enabled: fieldsEnabled,
              keyboardType: TextInputType.number,
              autofillHints: const [
                AutofillHints.oneTimeCode,
              ],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              autovalidateMode:
                  AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                hintText: 'Enter 8-digit code',
                prefixIcon: Icon(
                  Icons.pin_outlined,
                  color: AppColors.muted,
                ),
              ),
              validator: (value) {
                if (value == null ||
                    value.length != 8) {
                  return 'Enter the 8-digit verification code';
                }

                return null;
              },
            ),

            const SizedBox(height: 24),

            // New password
            const Text(
              'New password',
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            TextFormField(
              controller: passwordController,
              enabled: fieldsEnabled,
              obscureText: hidePassword,
              autocorrect: false,
              enableSuggestions: false,
              autovalidateMode:
                  AutovalidateMode.onUserInteraction,

              onChanged: (_) {
                setState(() {});

                // Revalidate confirmation automatically
                // whenever the new password changes.
                if (confirmPasswordController
                    .text.isNotEmpty) {
                  confirmKey.currentState?.validate();
                }
              },

              decoration: InputDecoration(
                hintText: 'Enter your new password',
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },
                  icon: Icon(
                    hidePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.muted,
                  ),
                ),
              ),

              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter your new password';
                }

                if (!isStrongPassword) {
                  return 'Password does not meet requirements';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            buildPasswordRequirements(),

            const SizedBox(height: 24),

            // Confirm password
            const Text(
              'Confirm new password',
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            TextFormField(
              key: confirmKey,
              controller: confirmPasswordController,
              enabled: fieldsEnabled,
              obscureText: hideConfirmPassword,
              autocorrect: false,
              enableSuggestions: false,
              autovalidateMode:
                  AutovalidateMode.onUserInteraction,

              onChanged: (_) {
                setState(() {});
              },

              decoration: InputDecoration(
                hintText: 'Re-enter your password',
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      hideConfirmPassword =
                          !hideConfirmPassword;
                    });
                  },
                  icon: Icon(
                    hideConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.muted,
                  ),
                ),
              ),

              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Confirm your new password';
                }

                if (value != passwordController.text) {
                  return 'Passwords do not match';
                }

                return null;
              },
            ),

            // Show matching status immediately
            if (passwordsMatch)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.green,
                      size: 17,
                    ),

                    SizedBox(width: 6),

                    Text(
                      'Passwords match',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 28),

            // Reset button
            FilledButton(
              onPressed: isSaving
                  ? null
                  : resetPassword,
              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      cleanupPending
                          ? 'Finish recovery'
                          : 'Reset password',
                    ),
            ),

            const SizedBox(height: 16),

            TextButton(
              onPressed: isSaving || cleanupPending
                  ? null
                  : () => Navigator.pop(context),
              child: const Text(
                'Request a new code',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isSaving && !cleanupPending,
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