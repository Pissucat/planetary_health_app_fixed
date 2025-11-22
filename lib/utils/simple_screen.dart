import 'package:flutter/material.dart';

Widget simpleScreen(String text) {
  return Scaffold(
    appBar: AppBar(
      title: Text(text),
      backgroundColor: Colors.green.shade700,
      foregroundColor: Colors.white,
    ),
    body: Center(
      child: Text(
        text,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
        textAlign: TextAlign.center,
      ),
    ),
  );
}
