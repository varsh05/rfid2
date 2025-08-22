import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/ble/ble_manager.dart';
import 'screens/home_screen.dart'; // Make sure this points to your main dashboard screen

void main() {
  runApp(
    // Provide a single instance of BleManager to the entire app.
    ChangeNotifierProvider(
      create: (context) => BleManager(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RFID Tree Tagger',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      // Launch the correct home screen
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
