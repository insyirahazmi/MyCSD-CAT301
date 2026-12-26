import 'package:flutter/material.dart';

// Standalone preview for the report. No Supabase configuration is required.
void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF38755B)),
      scaffoldBackgroundColor: const Color(0xFFFAFAF7),
    ),
    home: const AttendanceManagementPage(),
  ));
}

class AttendanceManagementPage extends StatelessWidget {
  const AttendanceManagementPage({
    super.key,
    this.eventName = 'Campus Leadership Workshop',
    this.eventDetails = '23 Dec 2026  •  Dewan Kuliah A',
  });

  final String eventName;
  final String eventDetails;

  static const green = Color(0xFF38755B);
  static const ink = Color(0xFF1F3A2E);
  static const muted = Color(0xFF5B6F66);
  static const border = Color(0xFFCBD3CC);

  // Fictional sample records for the UI prototype.
  static const participants = [
    ['Nur Aisyah', '23000001', 'Present'],
    ['Muhammad Amir', '23000002', 'Present'],
    ['Nur Iman', '23000003', 'Present'],
    ['Lim Wei Jun', '23000004', 'Absent'],
    ['Siti Hana', '23000005', 'Not marked'],
  ];

  @override
  Widget build(BuildContext context) {
    final present = participants.where((p) => p[2] == 'Present').length;
    final absent = participants.where((p) => p[2] == 'Absent').length;
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAF7),
        foregroundColor: ink,
        elevation: 0,
        title: const Text('Attendance Management',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3EFE8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        child: Icon(Icons.event_available_outlined),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(eventName,
                                style: const TextStyle(
                                    color: ink,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 19)),
                            const SizedBox(height: 5),
                            Text(eventDetails,
                                style: const TextStyle(color: muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _qrCheckIn(context),
                const SizedBox(height: 20),
                LayoutBuilder(builder: (context, constraints) {
                  final columns = constraints.maxWidth < 500 ? 2 : 4;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 10) / columns;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _summary('Registered', participants.length, width,
                          const Color(0xFFBFDDF2)),
                      _summary('Present', present, width,
                          const Color(0xFFE3EFE8)),
                      _summary('Absent', absent, width,
                          const Color(0xFFF4C4D4)),
                      _summary('Not marked',
                          participants.length - present - absent, width,
                          const Color(0xFFF8DF89)),
                    ],
                  );
                }),
                const SizedBox(height: 24),
                const Text('Registered Participants',
                    style: TextStyle(
                        color: ink, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const TextField(
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: 'Search by name or matric number',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12))),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                for (final participant in participants) _participant(participant),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {}, // UI only; no records are changed.
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Attendance'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _qrCheckIn(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('QR Check-in',
              style: TextStyle(
                  color: ink, fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 95,
                height: 95,
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAF7),
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(12),
                ),
                // Visual placeholder: not a valid scannable QR code.
                child: const Icon(Icons.qr_code_2, size: 75, color: ink),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Session not started',
                        style: TextStyle(
                            color: green, fontWeight: FontWeight.w700)),
                    SizedBox(height: 5),
                    Text('Display a temporary QR code for registered students to scan.',
                        style: TextStyle(color: muted)),
                    SizedBox(height: 4),
                    Text('QR preview only',
                        style: TextStyle(color: muted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () {}, // UI prototype only.
                style: FilledButton.styleFrom(
                    backgroundColor: green, foregroundColor: Colors.white),
                icon: const Icon(Icons.qr_code),
                label: const Text('Generate QR Code'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showQrFullScreen(context),
                icon: const Icon(Icons.fullscreen),
                label: const Text('Enlarge QR Code'),
              ),
              OutlinedButton(
                onPressed: null, // Session has not started.
                child: const Text('End Check-in'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // App-level full-screen preview. The placeholder is not a real QR code.
  void _showQrFullScreen(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (previewContext) => Scaffold(
          backgroundColor: const Color(0xFFFAFAF7),
          appBar: AppBar(
            backgroundColor: const Color(0xFFFAFAF7),
            foregroundColor: ink,
            title: const Text(
              'Attendance QR Code',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            leading: CloseButton(
              onPressed: () => Navigator.of(previewContext).pop(),
            ),
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Fit the QR inside phones, laptops, and projector windows.
                final qrSize = (constraints.biggest.shortestSide - 120)
                    .clamp(100.0, 500.0)
                    .toDouble();
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            eventName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.bold,
                              fontSize: 26,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            eventDetails,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: muted),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            width: qrSize,
                            height: qrSize,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: border),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: const Icon(
                                Icons.qr_code_2,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8DF89),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Session not started',
                              style: TextStyle(
                                  color: ink, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'QR preview only — not scannable',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary(String label, int count, double width, Color color) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$count',
              style: const TextStyle(
                  color: ink, fontWeight: FontWeight.w800, fontSize: 26)),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(color: ink, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _participant(List<String> participant) {
    final status = participant[2];
    final statusColor = status == 'Present'
        ? const Color(0xFFE3EFE8)
        : status == 'Absent'
            ? const Color(0xFFF4C4D4)
            : const Color(0xFFF8DF89);
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE3EFE8),
                foregroundColor: green,
                child: Icon(Icons.person_outline),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(participant[0],
                        style: const TextStyle(
                            color: ink, fontWeight: FontWeight.w600)),
                    Text(participant[1],
                        style: const TextStyle(color: muted, fontSize: 13)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20)),
                child: Text(status,
                    style: const TextStyle(
                        color: ink, fontWeight: FontWeight.w600, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 6,
            children: [
              TextButton.icon(
                onPressed: () {}, // UI only.
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('Present'),
                style: TextButton.styleFrom(foregroundColor: green),
              ),
              TextButton.icon(
                onPressed: () {}, // UI only.
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('Absent'),
                style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF9C3B49)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
