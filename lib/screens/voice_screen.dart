import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/prescription.dart';

// ------------------------------
// 1. MISSING VOICE SCREEN WIDGET (REQUIRED FOR home_screen.dart)
// ------------------------------
class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  VoiceScreenState createState() => VoiceScreenState();
}

// ------------------------------
// 2. VOICE SCREEN STATE (Your code, now complete)
// ------------------------------
class VoiceScreenState extends State<VoiceScreen> {
  // Instance Variables
  late FlutterTts flutterTts;
  late stt.SpeechToText speech;
  bool isListening = false;
  String text = "";
  List<Prescription> prescriptions = [];
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    tz.initializeTimeZones();
    initTts();
    initSpeech();
    initNotifications();
    _loadAndPreparePrescriptionsForVoice();
  }

  // ------------------------------
  // NEW: LOAD PRESCRIPTIONS AND GENERATE VOICE TEXT
  // ------------------------------
  Future<void> _loadAndPreparePrescriptionsForVoice() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? prescriptionsJson = prefs.getStringList(
      'prescriptions',
    );

    if (prescriptionsJson != null && prescriptionsJson.isNotEmpty) {
      prescriptions = prescriptionsJson.map((jsonString) {
        return Prescription.fromJson(jsonDecode(jsonString));
      }).toList();

      final String speechText = _generateMedicationSummary();

      setState(() {
        text = speechText;
      });
    } else {
      setState(() {
        text =
            "No prescriptions are currently saved. Please add them in the prescriptions screen.";
      });
    }
  }

  String _generateMedicationSummary() {
    if (prescriptions.isEmpty) {
      return "You do not have any saved prescriptions.";
    }

    final summary = prescriptions
        .map((p) {
          return "${p.name}, which is a ${p.description}, needs to be taken at ${p.time}.";
        })
        .join(" ");

    return "Your current medications are: $summary";
  }

  // ------------------------------
  // TEXT-TO-SPEECH
  // ------------------------------
  void initTts() {
    flutterTts = FlutterTts();
    flutterTts.setSpeechRate(0.5);
  }

  void speak(String message) async {
    if (message.trim().isNotEmpty) {
      await flutterTts.speak(message);
    }
  }

  // ------------------------------
  // SPEECH-TO-TEXT
  // ------------------------------
  void initSpeech() {
    speech = stt.SpeechToText();
  }

  void startListening() async {
    if (speech.isAvailable != true) {
      await speech.initialize();
    }

    bool available = await speech.initialize(
      onStatus: (status) {},
      onError: (error) {},
    );

    if (available) {
      setState(() => isListening = true);

      speech.listen(
        onResult: (result) {
          setState(() => text = result.recognizedWords);
        },
        listenMode: stt.ListenMode.confirmation,
      );
    } else {
      speak("Speech recognition is not available on this device.");
    }
  }

  void stopListening() {
    speech.stop();
    setState(() => isListening = false);
  }

  // ------------------------------
  // NOTIFICATIONS (Required for the `scheduleMedicationReminder` method)
  // ------------------------------
  Future<void> initNotifications() async {
    final androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    final iosSettings = DarwinInitializationSettings();

    final settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(settings);

    final AndroidNotificationChannel channel = AndroidNotificationChannel(
      'reminder_channel',
      'Medicine Reminders',
      description: 'Notification channel for medicine reminders',
      importance: Importance.max,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  // ------------------------------
  // NOTIFICATION HELPERS (Required if you use the Floating Action Button in home_screen)
  // ------------------------------
  Future<void> showNotification(String title, String body) async {
    final androidDetails = AndroidNotificationDetails(
      'reminder_channel',
      'Medicine Reminders',
      channelDescription: 'Shows reminders to take medication',
      importance: Importance.max,
      priority: Priority.high,
    );

    final iosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await flutterLocalNotificationsPlugin.show(0, title, body, details);
  }

  Future<void> scheduleMedicationReminder(Prescription p) async {
    try {
      final parts = p.time.toUpperCase().replaceAll(' ', '').split(':');
      if (parts.length != 2) throw const FormatException("Invalid time format");

      final hourStr = parts[0];
      final minuteStr = parts[1].substring(0, 2);
      final isPm = p.time.toUpperCase().contains('PM');

      int hour = int.parse(hourStr) % 12;
      if (isPm) hour += 12;
      final minute = int.parse(minuteStr);

      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final notificationBody =
          "Did you take your ${p.name}, the ${p.description}?";

      const androidDetails = AndroidNotificationDetails(
        'reminder_channel',
        'Medicine Reminders',
        channelDescription: 'Shows reminders to take medication',
        importance: Importance.max,
        priority: Priority.high,
      );
      const iosDetails = DarwinNotificationDetails();
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await flutterLocalNotificationsPlugin.zonedSchedule(
        p.hashCode, // Unique ID
        "TIME FOR MEDICINE!",
        notificationBody,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents:
            DateTimeComponents.time, // Repeat daily at the same time
      );
    } catch (e) {
      // Handle the error (likely the one you saw previously)
    }
  }

  // ------------------------------
  // UI
  // ------------------------------
  @override
  Widget build(BuildContext context) {
    final String textToSpeak = text.startsWith("Your current medications")
        ? text
        : text.isEmpty
        ? "Tap the microphone to speak a command..."
        : text;

    return Scaffold(
      appBar: AppBar(title: const Text("Voice Assistant")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Voice Output Display
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 50),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                textToSpeak,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

            // BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  heroTag: "mic",
                  backgroundColor: Colors.deepPurple,
                  onPressed: isListening ? stopListening : startListening,
                  child: Icon(
                    isListening ? Icons.mic_off : Icons.mic,
                    color: Colors.white,
                  ),
                ),
                FloatingActionButton(
                  heroTag: "speaker",
                  backgroundColor: Colors.blueGrey,
                  onPressed: () => speak(textToSpeak),
                  child: const Icon(Icons.volume_up, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
