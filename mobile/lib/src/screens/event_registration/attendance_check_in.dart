import 'package:flutter/material.dart';

// Standalone UI preview. Does not require camera permissions or Supabase.
void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF38755B)),
      scaffoldBackgroundColor: const Color(0xFFFAFAF7),
    ),
    home: const AttendanceCheckInPage(),
  ));
}

class AttendanceCheckInPage extends StatelessWidget {
  const AttendanceCheckInPage({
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAF7),
        foregroundColor: ink,
        title: const Text('Attendance Check-in',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      color: const Color(0xFFE3EFE8),
                      borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        child: Icon(Icons.event_available_outlined),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(eventName,
                                style: const TextStyle(
                                    color: ink,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18)),
                            const SizedBox(height: 4),
                            Text(eventDetails,
                                style: const TextStyle(color: muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Scan Attendance QR Code',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: ink, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text(
                  'Position the QR code displayed by the organiser inside the scanner.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted),
                ),
                const SizedBox(height: 20),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: ink,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: const Color(0xFFE3EFE8), width: 3),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.qr_code_scanner,
                                  color: Colors.white, size: 74),
                              SizedBox(height: 12),
                              Text('Camera preview',
                                  style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () {}, // UI prototype only.
                  style: FilledButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Start Scan'),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: green),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Attendance status',
                                style: TextStyle(
                                    color: ink, fontWeight: FontWeight.bold)),
                            SizedBox(height: 4),
                            Text('Not checked in',
                                style: TextStyle(color: muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Having trouble scanning? Ask the organiser to mark your attendance manually.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
