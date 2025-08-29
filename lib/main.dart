import 'package:flutter/material.dart';
import 'package:rfid/screens/scan_tag_screen.dart'; // Make sure this path is correct

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RFID Tagger',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // This line tells the app to open the ScanTagScreen when it starts.
      home: const ScanTagScreen(),
    );
  }
}
