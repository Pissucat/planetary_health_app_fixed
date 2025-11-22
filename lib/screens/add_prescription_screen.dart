import 'package:flutter/material.dart';
import '../models/prescription.dart';

class AddPrescriptionScreen extends StatefulWidget {
  const AddPrescriptionScreen({Key? key}) : super(key: key);

  @override
  State<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final timeCtrl = TextEditingController();
  final freqCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Medicine"),
        backgroundColor: Colors.deepPurple,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Medicine Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: "Appearance (e.g. small purple pill)",
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: timeCtrl,
                decoration: const InputDecoration(
                  labelText: "Time (e.g. 10:00 AM)",
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: freqCtrl,
                decoration: const InputDecoration(
                  labelText: "Frequency (e.g. Daily)",
                ),
              ),
              const SizedBox(height: 30),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Navigator.pop(
                      context,
                      Prescription(
                        name: nameCtrl.text,
                        description: descCtrl.text,
                        time: timeCtrl.text,
                        frequency: freqCtrl.text,
                      ),
                    );
                  }
                },
                child: const Text("Save", style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
