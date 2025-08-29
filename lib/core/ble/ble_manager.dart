import 'package:flutter/services.dart';

class BleManager {
  // Channel for sending commands to the native side
  static const MethodChannel _methodChannel = MethodChannel(
    'com.example.rfid/method',
  );

  // Channel for receiving tag data from the native side
  static const EventChannel _eventChannel = EventChannel(
    'com.example.rfid/event',
  );

  /// Tells the native SDK to start scanning for RFID tags.
  Future<void> startScan() async {
    try {
      await _methodChannel.invokeMethod('startScan');
    } on PlatformException catch (e) {
      print("Failed to start scan: '${e.message}'.");
    }
  }

  /// Tells the native SDK to stop scanning for RFID tags.
  Future<void> stopScan() async {
    try {
      await _methodChannel.invokeMethod('stopScan');
    } on PlatformException catch (e) {
      print("Failed to stop scan: '${e.message}'.");
    }
  }

  /// Sends data to be written to a specific RFID tag.
  /// [epc] is the ID of the tag to write to.
  /// [data] is the information to encode on the tag.
  Future<bool> writeDataToTag(String epc, String data) async {
    try {
      final bool success = await _methodChannel.invokeMethod('writeData', {
        'epc': epc,
        'data': data,
      });
      return success;
    } on PlatformException catch (e) {
      print("Failed to write data: '${e.message}'.");
      return false;
    }
  }

  /// A stream that emits RFID tag IDs (EPC) as they are scanned.
  /// The UI can listen to this stream to get real-time updates.
  Stream<String> get tagStream {
    return _eventChannel.receiveBroadcastStream().map(
      (dynamic event) => event.toString(),
    );
  }
}
