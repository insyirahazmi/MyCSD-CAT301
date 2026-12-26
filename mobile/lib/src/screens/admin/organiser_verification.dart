import 'package:flutter/material.dart';

// Standalone prototype; no authentication or database changes.
void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF38755B)),
          scaffoldBackgroundColor: const Color(0xFFFAFAF7)),
      home: const OrganiserVerificationPage(),
    ));

class OrganiserVerificationPage extends StatefulWidget {
  const OrganiserVerificationPage({super.key});

  @override
  State<OrganiserVerificationPage> createState() =>
      _OrganiserVerificationPageState();
}

class _OrganiserVerificationPageState extends State<OrganiserVerificationPage> {
  static const green = Color(0xFF38755B);
  static const ink = Color(0xFF1F3A2E);
  static const muted = Color(0xFF5B6F66);
  static const border = Color(0xFFCBD3CC);
  String filter = 'All';

  // Fictional applications for visual demonstration.
  final applications = const [
    ['Robotics and Innovation Club', 'C1005', 'robotics@example.org', '22 Dec 2026', 'Pending'],
    ['Digital Arts Society', 'C1012', 'digitalarts@example.org', '21 Dec 2026', 'Pending'],
    ['Community Outreach Club', 'C1016', 'outreach@example.org', '20 Dec 2026', 'Pending'],
    ['Student Photography Society', 'C1007', 'photo@example.org', '19 Dec 2026', 'Verified'],
    ['Campus Creative Club', 'C1018', 'creative@example.org', '18 Dec 2026', 'Rejected'],
  ];

  @override
  Widget build(BuildContext context) {
    final visible = applications.where((a) => filter == 'All' || a[4] == filter);
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF7),
      appBar: AppBar(
        title: const Text('Organiser Verification',
            style: TextStyle(fontWeight: FontWeight.w700)),
        foregroundColor: ink,
        backgroundColor: const Color(0xFFFAFAF7),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Organiser Applications',
                    style: TextStyle(color: ink, fontWeight: FontWeight.bold, fontSize: 23)),
                const SizedBox(height: 6),
                const Text('Review club registrations and verify organiser accounts.',
                    style: TextStyle(color: muted)),
                const SizedBox(height: 18),
                LayoutBuilder(builder: (context, constraints) {
                  final width = (constraints.maxWidth - 16) / 3;
                  return Row(
                    children: [
                      _summary('Pending', 3, width, const Color(0xFFF8DF89)),
                      const SizedBox(width: 8),
                      _summary('Verified', 1, width, const Color(0xFFE3EFE8)),
                      const SizedBox(width: 8),
                      _summary('Rejected', 1, width, const Color(0xFFF4C4D4)),
                    ],
                  );
                }),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final name in ['All', 'Pending', 'Verified', 'Rejected'])
                      ChoiceChip(
                        label: Text(name),
                        selected: filter == name,
                        selectedColor: const Color(0xFFE3EFE8),
                        onSelected: (_) => setState(() => filter = name),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final application in visible) _applicationCard(application),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary(String label, int value, double width, Color color) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value', style: const TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: ink, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _applicationCard(List<String> a) {
    final status = a[4];
    final statusColor = status == 'Pending'
        ? const Color(0xFFF8DF89)
        : status == 'Verified'
            ? const Color(0xFFE3EFE8)
            : const Color(0xFFF4C4D4);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE3EFE8),
                foregroundColor: green,
                child: Icon(Icons.groups_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(a[0],
                  style: const TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.bold))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(20)),
                child: Text(status, style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _detail('University registration code', a[1]),
          _detail('Organiser email', a[2]),
          _detail('Submitted on', a[3]),
          if (status == 'Pending') ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white),
                  onPressed: () {}, // Prototype: no approval is saved.
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Approve'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF96374A)),
                  onPressed: () {}, // Prototype: no rejection is saved.
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Reject'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _detail(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text.rich(TextSpan(
          style: const TextStyle(color: muted, fontSize: 13),
          children: [
            TextSpan(text: '$label: '),
            TextSpan(text: value, style: const TextStyle(color: ink, fontWeight: FontWeight.w600)),
          ],
        )),
      );
}
