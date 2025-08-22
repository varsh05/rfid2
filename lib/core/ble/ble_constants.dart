import 'package:flutter_blue_plus/flutter_blue_plus.dart';

// --- Device-Specific Bluetooth UUIDs (Corrected from Diagnostic Log) ---
final Guid SERVICE_UUID = Guid("6e400001-b5a3-f393-e0a9-e50e24dcca9e");
final Guid WRITE_CHARACTERISTIC_UUID = Guid(
  "6e400002-b5a3-f393-e0a9-e50e24dcca9e",
);
final Guid NOTIFY_CHARACTERISTIC_UUID = Guid(
  "6e400003-b5a3-f393-e0a9-e50e24dcca9e",
);

// --- RFID Reader Commands (Corrected from Vendor's Demo App) ---

/// Command to start a continuous inventory scan.
/// This is the primary command to begin reading tags and activate the "work" LED.
/// Command: BB 00 22 00 00 22 7E
const List<int> START_INVENTORY_COMMAND = [
  0xBB,
  0x00,
  0x22,
  0x00,
  0x00,
  0x22,
  0x7E,
];

/// Command to stop the continuous inventory scan.
/// Command: BB 00 23 00 00 23 7E
const List<int> STOP_INVENTORY_COMMAND = [
  0xBB,
  0x00,
  0x23,
  0x00,
  0x00,
  0x23,
  0x7E,
];
