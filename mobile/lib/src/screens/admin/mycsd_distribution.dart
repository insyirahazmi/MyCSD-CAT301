import 'package:flutter/material.dart';

// Standalone prototype; points and participant names are fictional.
void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF38755B)),
          scaffoldBackgroundColor: const Color(0xFFFAFAF7)),
      home: const MyCsdDistributionPage(),
    ));

class MyCsdDistributionPage extends StatelessWidget {
  const MyCsdDistributionPage({super.key});
  static const green = Color(0xFF38755B);
  static const ink = Color(0xFF1F3A2E);
  static const muted = Color(0xFF5B6F66);
  static const border = Color(0xFFCBD3CC);

  static const events = [
    ['Digital Safety Workshop', '18 Dec 2026', 'Persatuan Sains Komputer', 'Knowledge', '1'],
    ['Campus Leadership Workshop', '22 Dec 2026', 'Student Development Club', 'Leadership', '2'],
  ];
  static const participants = [
    [
      ['Nur Aisyah', '23000001', 'Present'],
      ['Muhammad Amir', '23000002', 'Present'],
      ['Nur Iman', '23000003', 'Present'],
      ['Lim Wei Jun', '23000004', 'Absent'],
    ],
    [
      ['Siti Hana', '23000005', 'Present'],
      ['Amir Hakim', '23000006', 'Present'],
      ['Tan Mei Ling', '23000007', 'Present'],
      ['Nur Farah', '23000008', 'Absent'],
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF7),
      appBar: AppBar(
        title: const Text('MyCSD Points Distribution',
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
                const Text('Select Event',
                    style: TextStyle(color: ink, fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Select a completed event with finalised attendance.',
                    style: TextStyle(color: muted)),
                const SizedBox(height: 18),
                for (int i = 0; i < events.length; i++)
                  _eventCard(context, i),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _eventCard(BuildContext context, int index) {
    final event = events[index];
    final eligible = participants[index]
        .where((p) => p[2] == 'Present')
        .length;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => _buildEventDetails(index)),
          ),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 49,
                      height: 49,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3EFE8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.event_available_outlined,
                          color: green, size: 27),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(event[0],
                              style: const TextStyle(
                                  color: ink, fontWeight: FontWeight.bold,
                                  fontSize: 18)),
                          const SizedBox(height: 5),
                          Text(event[2], style: const TextStyle(color: muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right, color: green),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    _eventInfo(Icons.calendar_today_outlined, event[1]),
                    _eventInfo(Icons.category_outlined, event[3]),
                    _eventInfo(Icons.people_outline, '$eligible eligible students'),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _badge('Attendance finalised', const Color(0xFFE3EFE8)),
                    _badge('Pending distribution', const Color(0xFFF8DF89)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _eventInfo(IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: muted),
          const SizedBox(width: 5),
          Flexible(child: Text(label,
              style: const TextStyle(color: muted, fontSize: 13))),
        ],
      );

  Widget _buildEventDetails(int selectedEvent) {
    final event = events[selectedEvent];
    final records = participants[selectedEvent];
    final eligible = records.where((p) => p[2] == 'Present').length;
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF7),
      appBar: AppBar(
        title: const Text('MyCSD Points Distribution',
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
                const Text('Review Attendance',
                    style: TextStyle(color: ink, fontWeight: FontWeight.bold, fontSize: 23)),
                const SizedBox(height: 6),
                const Text('Review finalised attendance before distributing MyCSD points.',
                    style: TextStyle(color: muted)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: const Color(0xFFE3EFE8),
                      borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event[0], style: const TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Text('${event[1]} • ${event[2]}', style: const TextStyle(color: muted)),
                      const SizedBox(height: 10),
                      Text('MyCSD core: ${event[3]}', style: const TextStyle(color: ink)),
                      const SizedBox(height: 4),
                      Text('Proposed award: ${event[4]} point(s) per eligible student',
                          style: const TextStyle(color: ink, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        _badge('Attendance finalised', const Color(0xFFFFFFFF)),
                        _badge('Pending distribution', const Color(0xFFF8DF89)),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(builder: (context, constraints) {
                  final width = (constraints.maxWidth - 16) / 3;
                  return Row(children: [
                    _summary('Participants', records.length, width, const Color(0xFFBFDDF2)),
                    const SizedBox(width: 8),
                    _summary('Eligible', eligible, width, const Color(0xFFE3EFE8)),
                    const SizedBox(width: 8),
                    _summary('Not eligible', records.length - eligible, width, const Color(0xFFF4C4D4)),
                  ]);
                }),
                const SizedBox(height: 22),
                const Text('Participant Eligibility',
                    style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                for (final p in records) _participant(p),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {}, // Prototype only: no point awards are created.
                  style: FilledButton.styleFrom(
                      backgroundColor: green, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  icon: const Icon(Icons.workspace_premium_outlined),
                  label: Text('Distribute MyCSD Points ($eligible students)'),
                ),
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$value', style: const TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: ink, fontSize: 12)),
      ]),
    );
  }

  Widget _badge(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w600)),
      );

  Widget _participant(List<String> record) {
    final present = record[2] == 'Present';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white, border: Border.all(color: border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        const CircleAvatar(backgroundColor: Color(0xFFE3EFE8), foregroundColor: green,
            child: Icon(Icons.person_outline)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(record[0], style: const TextStyle(color: ink, fontWeight: FontWeight.bold)),
          Text('${record[1]} • ${record[2]}', style: const TextStyle(color: muted, fontSize: 12)),
        ])),
        _badge(present ? 'Eligible' : 'Not eligible',
          present ? const Color(0xFFE3EFE8) : const Color(0xFFF4C4D4)),
      ]),
    );
  }
}
