import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ElderlyMedApp());
}

class ElderlyMedApp extends StatelessWidget {
  const ElderlyMedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elderly Medication App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // FIX: Change the seedColor from green to deepPurple \\TEST
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
