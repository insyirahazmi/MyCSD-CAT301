
import 'package:flutter/material.dart';
import 'src/screens/edm/edm_ui.dart';

void main() => runApp(const EdmDemoApp());

class EdmDemoApp extends StatelessWidget {
  const EdmDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyCSD EDM Preview',
      debugShowCheckedModeBanner: false,
      theme: edmTheme(),
      home: const EdmDemoHome(),
    );
  }
}
