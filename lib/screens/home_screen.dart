import 'package:flutter/material.dart';
import '../widgets/home_button.dart';
import 'prescriptions_screen.dart';
import 'pharmacy_screen.dart';
import 'voice_screen.dart';
import 'bp_logs_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Define the primary purple color for the theme
    const Color primaryPurple = Color(0xFF673AB7); // DeepPurple

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Health Dashboard",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.mic_none, size: 30),
            tooltip: 'Voice Assistant',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const VoiceScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.medication, size: 30),
            tooltip: 'Prescriptions',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrescriptionsScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: [
            HomeButton(
              Icons.local_pharmacy,
              "Delivery",
              PharmacyScreen(), // Must be non-const due to HomeButton's color argument
              color: primaryPurple.withOpacity(0.8),
            ),
            HomeButton(
              Icons.monitor_heart,
              "BP Logs",
              BpLogsScreen(),
              color: primaryPurple.withOpacity(0.6),
            ),
            HomeButton(
              Icons.history,
              "History",
              HistoryScreen(), // Must be non-const
              color: primaryPurple.withOpacity(0.4),
            ),
            HomeButton(
              Icons.settings,
              "Settings",
              SettingsScreen(),
              color: primaryPurple.withOpacity(0.2),
            ),
            HomeButton(
              Icons.medication,
              "Prescriptions",
              PrescriptionsScreen(),
              color: primaryPurple,
            ),
            HomeButton(
              Icons.mic,
              "Voice Reminders",
              VoiceScreen(),
              color: primaryPurple,
            ),
          ],
        ),
      ),
    );
  }
}
