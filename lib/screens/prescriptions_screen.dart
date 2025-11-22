import 'dart:convert'; // Import for JSON encoding/decoding
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import storage
import 'add_prescription_screen.dart';
import '../models/prescription.dart';

class PrescriptionsScreen extends StatefulWidget {
  const PrescriptionsScreen({super.key});

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen> {
  List<Prescription> prescriptions = [];
  final MaterialColor primaryPurple = Colors.deepPurple;
  static const String _storageKey =
      'prescriptions'; // Key for SharedPreferences

  @override
  void initState() {
    super.initState();
    _loadPrescriptions(); // Load data when the screen starts
  }

  // ------------------------------
  // DATA PERSISTENCE METHODS
  // ------------------------------

  // Load prescriptions from local storage
  Future<void> _loadPrescriptions() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? prescriptionsJson = prefs.getStringList(_storageKey);

    if (prescriptionsJson != null) {
      setState(() {
        prescriptions = prescriptionsJson.map((jsonString) {
          // Decode JSON string to Map, then use the model's factory constructor
          return Prescription.fromJson(jsonDecode(jsonString));
        }).toList();
      });
    }
  }

  // Save the current list of prescriptions to local storage
  Future<void> _savePrescriptions() async {
    final prefs = await SharedPreferences.getInstance();
    // Convert the List<Prescription> to a List<JSON Map>, then to a List<String>
    final List<String> prescriptionsJson = prescriptions
        .map((p) => jsonEncode(p.toJson()))
        .toList();

    await prefs.setStringList(_storageKey, prescriptionsJson);
  }

  // ------------------------------
  // WIDGET BUILDER
  // ------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Prescriptions",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryPurple,
        onPressed: () async {
          final newPrescription = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPrescriptionScreen()),
          );

          if (newPrescription != null) {
            setState(() {
              prescriptions.add(newPrescription);
              // Save to local storage immediately after adding
              _savePrescriptions();
              // TODO: Schedule notification here using the local_notifications package
            });
          }
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: prescriptions.isEmpty
          ? const Center(
              child: Text(
                "No medicines added yet",
                style: TextStyle(fontSize: 20, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: prescriptions.length,
              itemBuilder: (context, index) {
                final p = prescriptions[index];
                return Card(
                  color: primaryPurple.shade50,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: Icon(
                      Icons.medication,
                      color: primaryPurple.shade700,
                      size: 30,
                    ),
                    title: Text(
                      p.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryPurple.shade900,
                      ),
                    ),
                    subtitle: Text(
                      "Appearance: ${p.description}\nTime: ${p.time} | Frequency: ${p.frequency}",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
