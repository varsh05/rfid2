// In ble_constants.dart

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

// --- CORRECT Device-Specific Bluetooth UUIDs ---
final Guid SERVICE_UUID = Guid("0000ffe0-0000-1000-8000-00805f9b34fb");
final Guid WRITE_CHARACTERISTIC_UUID = Guid(
  "0000ffe2-0000-1000-8000-00805f9b34fb",
);
final Guid NOTIFY_CHARACTERISTIC_UUID = Guid(
  "0000ffe1-0000-1000-8000-00805f9b34fb",
);

// --- RFID Reader Commands ---
const List<int> START_INVENTORY_COMMAND = [
  0xBB,
  0x00,
  0x22,
  0x00,
  0x00,
  0x22,
  0x7E,
];
const List<int> STOP_INVENTORY_COMMAND = [
  0xBB,
  0x00,
  0x23,
  0x00,
  0x00,
  0x23,
  0x7E,
];
