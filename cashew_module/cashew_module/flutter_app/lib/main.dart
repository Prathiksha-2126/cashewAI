import 'package:flutter/material.dart';
import 'screens/detection_screen.dart';

void main() {
  runApp(const CashewApp());
}

class CashewApp extends StatelessWidget {
  const CashewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashewAI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: DetectionScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
