import 'package:flutter/material.dart';

// Standalone UI preview. No Supabase or other packages required.
void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF38755B)),
        scaffoldBackgroundColor: const Color(0xFFFAFAF7),
      ),
      home: const StudentParticipationHistoryPage(),
    ));

class StudentParticipationHistoryPage extends StatelessWidget {
  const StudentParticipationHistoryPage({super.key});

  static const green = Color(0xFF38755B);
  static const ink = Color(0xFF1F3A2E);
  static const muted = Color(0xFF5B6F66);
  static const border = Color(0xFFCBD3CC);

  // Fictional data for the UI prototype, not actual MyCSD award rules.
  static const records = [
    ParticipationRecord(
      eventName: 'Campus Volunteer Day',
      organiser: 'Sukarelawan USM',
      date: '20 Dec 2026',
      venue: 'USM Main Campus',
      core: 'Community Service',
      attended: true,
      awardStatus: 'Awarded',
      points: 2,
    ),
    ParticipationRecord(
      eventName: 'Digital Safety Workshop',
      organiser: 'Persatuan Sains Komputer',
      date: '18 Dec 2026',
      venue: 'School of Computer Sciences',
      core: 'Knowledge',
      attended: true,
      awardStatus: 'Pending',
    ),
    ParticipationRecord(
      eventName: 'Inter-School Sports Day',
      organiser: 'Sports and Recreation Club',
      date: '15 Dec 2026',
      venue: 'USM Sports Complex',
      core: 'Sports',
      attended: false,
      awardStatus: 'Not eligible',
    ),
    ParticipationRecord(
      eventName: 'Career Preparation Talk',
      organiser: 'Student Development Club',
      date: '12 Dec 2026',
      venue: 'Dewan Kuliah A',
      core: 'Leadership',
      attended: true,
      awardStatus: 'Awarded',
      points: 1,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final attended = records.where((r) => r.attended).length;
    final points = records.fold<int>(0, (sum, r) => sum + r.points);
    final pending = records.where((r) => r.awardStatus == 'Pending').length;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF7),
      appBar: AppBar(
        title: const Text('Participation History',
            style: TextStyle(fontWeight: FontWeight.w700)),
        foregroundColor: ink,
        backgroundColor: const Color(0xFFFAFAF7),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: green,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 27,
                        backgroundColor: Color(0xFFE3EFE8),
                        foregroundColor: green,
                        child: Icon(Icons.workspace_premium_outlined, size: 29),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total MyCSD Points',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15)),
                            const SizedBox(height: 5),
                            Text('$points',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(builder: (context, constraints) {
                  final width = (constraints.maxWidth - 16) / 3;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _summary('Past events', records.length, width,
                          const Color(0xFFBFDDF2)),
                      const SizedBox(width: 8),
                      _summary('Attended', attended, width,
                          const Color(0xFFE3EFE8)),
                      const SizedBox(width: 8),
                      _summary('Pending awards', pending, width,
                          const Color(0xFFF8DF89)),
                    ],
                  );
                }),
                const SizedBox(height: 24),
                const Text('Past Events',
                    style: TextStyle(
                        color: ink,
                        fontSize: 21,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                for (final record in records) _eventCard(record),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value',
              style: const TextStyle(
                  color: ink, fontWeight: FontWeight.w800, fontSize: 25)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: ink, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _eventCard(ParticipationRecord record) {
    final awarded = record.awardStatus == 'Awarded';
    final pending = record.awardStatus == 'Pending';
    final awardColor = awarded
        ? const Color(0xFFE3EFE8)
        : pending
            ? const Color(0xFFF8DF89)
            : const Color(0xFFF4E8EB);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                    color: const Color(0xFFE3EFE8),
                    borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.event_available_outlined, color: green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.eventName,
                        style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(record.organiser,
                        style: const TextStyle(color: muted, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _detail(Icons.calendar_today_outlined, record.date),
              _detail(Icons.location_on_outlined, record.venue),
              _detail(Icons.category_outlined, record.core),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: border),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.start,
            children: [
              _badge(
                record.attended ? 'Attendance: Present' : 'Attendance: Absent',
                record.attended
                    ? const Color(0xFFE3EFE8)
                    : const Color(0xFFF4C4D4),
                record.attended ? Icons.check_circle_outline : Icons.cancel_outlined,
              ),
              _badge('MyCSD: ${record.awardStatus}', awardColor,
                  Icons.workspace_premium_outlined),
            ],
          ),
          if (awarded) ...[
            const SizedBox(height: 9),
            Text(
              '+${record.points} MyCSD ${record.points == 1 ? 'point' : 'points'}',
              style: const TextStyle(
                  color: green, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
          if (pending) ...[
            const SizedBox(height: 9),
            const Text('Awaiting MyCSD points distribution.',
                style: TextStyle(color: muted, fontSize: 13)),
          ],
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: muted),
        const SizedBox(width: 5),
        Flexible(
          child: Text(text,
              style: const TextStyle(color: muted, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _badge(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: ink),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label,
                style: const TextStyle(
                    color: ink, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class ParticipationRecord {
  const ParticipationRecord({
    required this.eventName,
    required this.organiser,
    required this.date,
    required this.venue,
    required this.core,
    required this.attended,
    required this.awardStatus,
    this.points = 0,
  });

  final String eventName;
  final String organiser;
  final String date;
  final String venue;
  final String core;
  final bool attended;
  final String awardStatus;
  final int points;
}
