import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';
import '../auth/change_password.dart';

class OrganiserProfilePage extends StatefulWidget {
  const OrganiserProfilePage({super.key});

  @override
  State<OrganiserProfilePage> createState() =>
      _OrganiserProfilePageState();
}

class _OrganiserProfilePageState extends State<OrganiserProfilePage> {
  final supabase = Supabase.instance.client;

  late Future<Map<String, dynamic>?> profileFuture;

  @override
  void initState() {
    super.initState();
    profileFuture = getOrganiserProfile();
  }

  // Retrieve the currently logged-in organiser's profile.
  Future<Map<String, dynamic>?> getOrganiserProfile() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return null;
    }

    final organiser = await supabase
        .from('organiser')
        .select('orga_id, orga_name')
        .eq('orga_id', user.id)
        .maybeSingle();

    if (organiser == null) {
      return null;
    }

    return {
      ...organiser,
      'orga_email': user.email ?? '',
    };
  }

  void reloadProfile() {
    setState(() {
      profileFuture = getOrganiserProfile();
    });
  }

  Future<void> changePassword() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const ChangePasswordPage(),
      ),
    );

    if (changed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully.')),
      );
    }
  }

  Widget profileItem(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.green),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Organiser Profile'),
      ),

      body: FutureBuilder<Map<String, dynamic>?>(
        future: profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.hasError
                          ? 'Unable to load your organiser profile.'
                          : 'Organiser profile not found. Please sign in.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: reloadProfile,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final organiser = snapshot.data!;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.yellow,
                          child: Icon(
                            Icons.groups_outlined,
                            size: 40,
                            color: AppColors.green,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Text(
                          organiser['orga_name'].toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          'Organiser account',
                          style: TextStyle(
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Organisation Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Card(
                    color: AppColors.white,
                    child: Column(
                      children: [
                        profileItem(
                          Icons.groups_outlined,
                          'Organisation name',
                          organiser['orga_name'].toString(),
                        ),
                        const Divider(height: 1),
                        profileItem(
                          Icons.email_outlined,
                          'Registered email',
                          organiser['orga_email'].toString(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: changePassword,
                    icon: const Icon(Icons.lock_outline),
                    label: const Text('Change password'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
