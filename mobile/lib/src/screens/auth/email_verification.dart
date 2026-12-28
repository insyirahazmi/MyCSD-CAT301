import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../theme/app_theme.dart';

/// Verifies the email for an existing signup request.
/// Returns true only after verification and local sign-out succeed.
class EmailVerificationPage extends StatefulWidget {
  const EmailVerificationPage({
    super.key,
    required this.email,
    this.codeAlreadySent = true,
  });

  final String email;
  final bool codeAlreadySent;

  @override
  State<EmailVerificationPage> createState() =>
      _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  final supabase = Supabase.instance.client;
  final formKey = GlobalKey<FormState>();
  final codeController = TextEditingController();

  // Match the eight-digit OTP received from this Supabase project.
  static const int otpLength = 8;
  static const int resendDelay = 60;

  Timer? countdown;
  int secondsRemaining = 0;
  bool isBusy = false;
  bool codeRequested = false;
  bool emailVerified = false;
  String? verificationSessionId;
  String? message;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    codeRequested = widget.codeAlreadySent;
    if (codeRequested) startCountdown();
  }

  @override
  void dispose() {
    countdown?.cancel();
    codeController.dispose();
    super.dispose();
  }

  void startCountdown() {
    countdown?.cancel();
    secondsRemaining = resendDelay;

    countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        secondsRemaining--;
      });

      if (secondsRemaining <= 0) timer.cancel();
    });
  }

  Future<void> resendCode() async {
    if (isBusy || verificationSessionId != null || secondsRemaining > 0) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      isBusy = true;
      message = null;
    });

    try {
      // Resend only a signup confirmation, not a password-reset OTP.
      await supabase.auth.resend(
        type: OtpType.signup,
        email: widget.email,
      );

      if (!mounted) return;
      codeController.clear();
      formKey.currentState?.reset();

      setState(() {
        codeRequested = true;
        isError = false;
        message = 'If this account is awaiting verification, '
            'a new code will be sent to your email. '
            'Please check your inbox and junk folder.';
        startCountdown();
      });
    } on AuthException {
      if (!mounted) return;
      setState(() {
        isError = true;
        message = 'Unable to request a code right now. '
            'Please wait and try again.';
        startCountdown();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        isError = true;
        message = 'Please check your internet connection and try again.';
      });
    } finally {
      if (mounted) setState(() => isBusy = false);
    }
  }

  Future<void> verifyCode() async {
    if (isBusy) return;

    if (verificationSessionId != null) {
      setState(() => isBusy = true);
      await finishVerification();
      return;
    }

    if (!formKey.currentState!.validate()) return;

    final code = codeController.text.trim();
    FocusScope.of(context).unfocus();

    setState(() {
      isBusy = true;
      message = null;
    });

    try {
      final response = await supabase.auth.verifyOTP(
        type: OtpType.email,
        email: widget.email,
        token: code,
      );

      final session = response.session;
      if (session == null) {
        throw StateError('Verification session unavailable');
      }

      final user = session.user;
      verificationSessionId = user.id;

      // Only accept confirmation for the requested email account.
      emailVerified =
          user.email?.trim().toLowerCase() ==
              widget.email.trim().toLowerCase() &&
          user.emailConfirmedAt != null &&
          supabase.auth.currentUser?.id == user.id;
    } on AuthException {
      if (!mounted) return;
      setState(() {
        isBusy = false;
        isError = true;
        message = 'The verification code is invalid or expired. '
            'Please try the latest code or request a new one.';
      });
      return;
    } catch (_) {
      if (verificationSessionId == null) {
        if (!mounted) return;
        setState(() {
          isBusy = false;
          isError = true;
          message = 'Unable to verify your email. Please try again.';
        });
        return;
      }
    }

    await finishVerification();
  }

  Future<void> finishVerification() async {
    // The authenticated OTP session is temporary. Return to normal login
    // so the existing student and organiser role checks still run.
    final sessionId = verificationSessionId;
    try {
      if (sessionId != null && supabase.auth.currentUser?.id == sessionId) {
        await supabase.auth.signOut(scope: SignOutScope.local);
      }
    } catch (_) {
      // Check whether the session remains active below.
    }

    if (!mounted) return;

    if (sessionId != null && supabase.auth.currentUser?.id == sessionId) {
      setState(() {
        isBusy = false;
        isError = true;
        message = 'Sign-out could not be completed. '
            'Tap Finish verification to retry.';
      });
      return;
    }

    setState(() {
      isBusy = false;
      verificationSessionId = null;
    });

    if (emailVerified) {
      Navigator.pop(context, true);
      return;
    }

    setState(() {
      isError = true;
      message = 'Email confirmation could not be established. '
          'Please request a new code.';
    });
  }

  Widget decorativeCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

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
                  onPressed: isBusy || verificationSessionId != null
                      ? null
                      : () => Navigator.pop(context, false),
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
                    Icons.mark_email_read_outlined,
                    color: AppColors.green,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Verify your\nemail.',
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

  Widget buildForm() {
    final canEdit = !isBusy && verificationSessionId == null;

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Email verification',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              codeRequested
                  ? 'Enter the verification code sent to:'
                  : 'Enter your existing code or request a new one for:',
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 6),
            Text(
              widget.email,
              style: const TextStyle(
                color: AppColors.green,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Verification code',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: codeController,
              enabled: canEdit,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(otpLength),
              ],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                hintText: 'Enter 8-digit code',
                prefixIcon: Icon(Icons.pin_outlined, color: AppColors.muted),
              ),
              validator: (value) {
                if (value == null || value.length != otpLength) {
                  return 'Enter the 8-digit verification code';
                }
                return null;
              },
              onFieldSubmitted: (_) => verifyCode(),
            ),
            if (message != null) ...[
              const SizedBox(height: 14),
              Text(
                message!,
                style: TextStyle(
                  color: isError ? Colors.red.shade700 : AppColors.green,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: isBusy ? null : verifyCode,
              child: isBusy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      verificationSessionId != null
                          ? 'Finish verification'
                          : 'Verify email',
                    ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: canEdit && secondsRemaining == 0
                  ? resendCode
                  : null,
              child: Text(
                secondsRemaining > 0
                    ? 'Resend code in ${secondsRemaining}s'
                    : codeRequested
                        ? 'Resend verification code'
                        : 'Request verification code',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Check your junk or spam folder if you cannot find the email. '
              'Never share your verification code with anyone.',
              style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: canEdit
                  ? () => Navigator.pop(context, false)
                  : null,
              child: const Text('Verify later'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isBusy && verificationSessionId == null,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    buildHeader(),
                    buildForm(),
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