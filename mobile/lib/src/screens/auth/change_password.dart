import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final supabase = Supabase.instance.client;
  final formKey = GlobalKey<FormState>();

  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  late final String? accountId;
  bool isSaving = false;
  bool hidePasswords = true;

  @override
  void initState() {
    super.initState();
    accountId = supabase.auth.currentUser?.id;
  }

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> changePassword() async {
    if (isSaving || !formKey.currentState!.validate()) return;

    final user = supabase.auth.currentUser;

    // Prevent updating an account other than the one that opened this page.
    if (user == null || user.id != accountId) {
      showMessage('Please sign in again.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // Supabase Auth handles the password update, not the profile tables.
      await supabase.auth.updateUser(
        UserAttributes(
          currentPassword: currentPasswordController.text,
          password: newPasswordController.text,
        ),
      );

      if (!mounted) return;

      // The calling profile page will display a success message.
      Navigator.pop(context, true);
    } on AuthException {
      showMessage(
        'Unable to change password. Check your current password '
        'and password requirements, or sign in again before retrying.',
      );
    } catch (_) {
      showMessage('Unable to change password. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget passwordField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: hidePasswords,
      autocorrect: false,
      enableSuggestions: false,
      enabled: !isSaving,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
      ),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Change Password'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: formKey,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    passwordField(
                      label: 'Current password',
                      controller: currentPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter your current password';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    passwordField(
                      label: 'New password',
                      controller: newPasswordController,
                      validator: (value) {
                        if (value == null || value.length < 8) {
                          return 'Use at least 8 characters';
                        }
                        if (value == currentPasswordController.text) {
                          return 'Choose a different password';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    passwordField(
                      label: 'Confirm new password',
                      controller: confirmPasswordController,
                      validator: (value) {
                        if (value != newPasswordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 8),

                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show passwords'),
                      value: !hidePasswords,
                      onChanged: isSaving ? null : (value) {
                        setState(() {
                          hidePasswords = !(value ?? false);
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    FilledButton(
                      onPressed: isSaving ? null : changePassword,
                      child: Text(
                        isSaving ? 'Saving...' : 'Update password',
                      ),
                    ),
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
