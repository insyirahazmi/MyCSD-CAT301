import 'package:flutter/material.dart';
import 'organiser_verification.dart' show OrganiserVerificationPage;
import 'mycsd_distribution.dart' show MyCsdDistributionPage;

// Standalone UI preview. No login or Supabase calls.
void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF38755B)),
          scaffoldBackgroundColor: const Color(0xFFFAFAF7)),
      home: const AdminDashboardPage(),
    ));

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  static const green = Color(0xFF38755B);
  static const ink = Color(0xFF1F3A2E);
  static const muted = Color(0xFF5B6F66);
  static const border = Color(0xFFCBD3CC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAF7),
        foregroundColor: ink,
        title: const Text('MyCSD Event System',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: CircleAvatar(
              backgroundColor: Color(0xFFE3EFE8),
              foregroundColor: green,
              child: Icon(Icons.admin_panel_settings_outlined),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: green,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Admin Dashboard',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 25)),
                        SizedBox(height: 6),
                        Text('Manage organiser accounts and MyCSD distributions.',
                            style: TextStyle(color: Color(0xFFE3EFE8))),
                      ],
                    )),
                    SizedBox(width: 12),
                    Icon(Icons.dashboard_outlined, size: 38, color: Colors.white),
                  ]),
                ),
                const SizedBox(height: 24),
                const Text('Overview',
                    style: TextStyle(color: ink, fontSize: 21, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                LayoutBuilder(builder: (context, constraints) {
                  final columns = constraints.maxWidth < 550 ? 2 : 3;
                  final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
                  return Wrap(spacing: 10, runSpacing: 10, children: [
                    _stat('Pending organiser applications', 3, Icons.person_add_alt_1_outlined, width,
                        const Color(0xFFF8DF89)),
                    _stat('Pending Event Verification', 0, Icons.account_box_outlined, width,
                        const Color(0xFFF4C4D4)),
                    _stat('Events awaiting distribution', 2, Icons.event_available_outlined, width,
                        const Color(0xFFBFDDF2)),
                    _stat('Eligible students', 6, Icons.workspace_premium_outlined, width,
                        const Color(0xFFE3EFE8)),
                  ]);
                }),
                const SizedBox(height: 24),
                const Text('Management',
                    style: TextStyle(color: ink, fontSize: 21, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _managementCard(
                  title: 'Organiser Verification',
                  description: 'Review organiser applications and university registration codes.',
                  count: '3 pending',
                  icon: Icons.verified_user_outlined,
                  color: const Color(0xFFF8DF89),
                  onTap: () => Navigator.push<void>(context,
                      MaterialPageRoute<void>(builder: (_) => const OrganiserVerificationPage())),
                ),
                const SizedBox(height: 12),
                _managementCard(
                  title: 'MyCSD Points Distribution',
                  description: 'Review finalised attendance and award points to eligible students.',
                  count: '2 events pending',
                  icon: Icons.workspace_premium_outlined,
                  color: const Color(0xFFBFDDF2),
                  onTap: () => Navigator.push<void>(context,
                      MaterialPageRoute<void>(builder: (_) => const MyCsdDistributionPage())),
                ),
                const SizedBox(height: 12),
                _managementCard(
                  title: 'Event Verification',
                  description: 'Verify new event register',
                  count: '0 events pending',
                  icon: Icons.account_box_outlined,
                  color: const Color(0xFFF4C4D4),
                  onTap: () => Navigator.push<void>(context,
                      MaterialPageRoute<void>(builder: (_) => const MyCsdDistributionPage())),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, int value, IconData icon, double width, Color color) {
    return Container(
      width: width,
      height: 137,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: ink, size: 23),
        const SizedBox(height: 6),
        Text('$value', style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 28)),
        const Spacer(),
        Text(label, style: const TextStyle(color: ink, fontSize: 13)),
      ]),
    );
  }

  Widget _managementCard({
    required String title,
    required String description,
    required String count,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 49, height: 49,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: ink),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.bold, fontSize: 17)),
              const SizedBox(height: 5),
              Text(description, style: const TextStyle(color: muted, fontSize: 13)),
              const SizedBox(height: 8),
              Text(count, style: const TextStyle(color: green, fontWeight: FontWeight.w700, fontSize: 13)),
            ])),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: green),
          ]),
        ),
      ),
    );
  }
}
