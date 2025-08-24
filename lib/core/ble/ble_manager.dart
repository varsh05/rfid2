import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'ble_constants.dart';
import '../models/tag_data.dart';

// --- MERGED PARSER CLASS ---
class BleParser {
  static List<TagData> parseInventoryResponse(List<int> rawData) {
    final List<TagData> tags = [];
    String hexData = rawData
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join('');

    if (hexData.toUpperCase().startsWith('BB0222')) {
      try {
        int tagCount = int.parse(hexData.substring(12, 14), radix: 16);
        int cursor = 14;
        for (int i = 0; i < tagCount; i++) {
          if (cursor + 4 > hexData.length) break;
          int epcLenInWords = int.parse(
            hexData.substring(cursor, cursor + 2),
            radix: 16,
          );
          int epcLenInChars = epcLenInWords * 4;
          cursor += 2;
          if (cursor + epcLenInChars > hexData.length) break;
          String epc = hexData.substring(cursor, cursor + epcLenInChars);
          cursor += epcLenInChars;
          if (cursor + 2 > hexData.length) break;
          int rssiRaw = int.parse(
            hexData.substring(cursor, cursor + 2),
            radix: 16,
          );
          int rssi = (rssiRaw > 127) ? rssiRaw - 256 : rssiRaw;
          cursor += 2;
          tags.add(TagData(epc: epc.toUpperCase(), rssi: rssi));
        }
      } catch (e) {
        print("Error parsing BLE packet: $e");
      }
    }
    return tags;
  }
}

// --- BLE MANAGER CLASS ---
enum BleStatus { disconnected, scanning, connecting, connected }

class BleManager extends ChangeNotifier {
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _writeCharacteristic;
  BluetoothCharacteristic? _notifyCharacteristic;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothAdapterState>? _adapterStateSubscription;
  StreamSubscription<List<int>>? _notificationSubscription;
  Timer? _keepAliveTimer; // Timer for the keep-alive ping

  BleStatus _status = BleStatus.disconnected;
  List<ScanResult> _scanResults = [];
  TagData? _lastTagRead;
  bool _isInventoryRunning = false;

  BleStatus get status => _status;
  List<ScanResult> get scanResults => _scanResults;
  TagData? get lastTagRead => _lastTagRead;
  BluetoothDevice? get connectedDevice => _connectedDevice;
  bool get isInventoryRunning => _isInventoryRunning;

  BleManager() {
    _adapterStateSubscription = FlutterBluePlus.adapterState.listen(
      _onAdapterStateChanged,
    );
  }

  void _onAdapterStateChanged(BluetoothAdapterState state) {
    if (state == BluetoothAdapterState.off) {
      _cleanupConnection();
    }
  }

  void _cleanupConnection() {
    _keepAliveTimer?.cancel();
    _status = BleStatus.disconnected;
    _connectedDevice = null;
    _writeCharacteristic = null;
    _notifyCharacteristic = null;
    _isInventoryRunning = false;
    _notificationSubscription?.cancel();
    _scanSubscription?.cancel();
    notifyListeners();
  }

  Future<void> startScan() async {
    if (_status == BleStatus.scanning) return;
    _status = BleStatus.scanning;
    _scanResults = [];
    notifyListeners();
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      _scanResults = results
          .where((r) => r.device.platformName.isNotEmpty)
          .toList();
      notifyListeners();
    });
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    if (_status == BleStatus.scanning) {
      _status = BleStatus.disconnected;
      notifyListeners();
    }
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();
  }

  Future<void> connect(BluetoothDevice device) async {
    if (_status == BleStatus.connecting || _status == BleStatus.connected)
      return;
    await stopScan();
    _status = BleStatus.connecting;
    notifyListeners();
    device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected) {
        if (_status != BleStatus.disconnected) {
          print("Device disconnected.");
          _cleanupConnection();
        }
      }
    });
    try {
      await device.connect();
      _connectedDevice = device;
      await _discoverServices();
    } catch (e) {
      print("Error connecting to device: $e");
      _cleanupConnection();
    }
  }

  Future<void> disconnect() async {
    _keepAliveTimer?.cancel();
    await _connectedDevice?.disconnect();
  }

  Future<void> _discoverServices() async {
    if (_connectedDevice == null) return;
    try {
      List<BluetoothService> services = await _connectedDevice!
          .discoverServices();
      for (var service in services) {
        if (service.uuid == SERVICE_UUID) {
          for (var char in service.characteristics) {
            if (char.uuid == WRITE_CHARACTERISTIC_UUID)
              _writeCharacteristic = char;
            if (char.uuid == NOTIFY_CHARACTERISTIC_UUID)
              _notifyCharacteristic = char;
          }
        }
      }
      if (_writeCharacteristic != null && _notifyCharacteristic != null) {
        await _setupNotifications();
        _startKeepAlive(); // Start the keep-alive timer
        _status = BleStatus.connected;
      } else {
        await disconnect();
      }
    } catch (e) {
      await disconnect();
    } finally {
      notifyListeners();
    }
  }

  Future<void> _setupNotifications() async {
    if (_notifyCharacteristic == null) return;
    await _notifyCharacteristic!.setNotifyValue(true);
    _notificationSubscription = _notifyCharacteristic!.lastValueStream.listen((
      rawData,
    ) {
      final tags = BleParser.parseInventoryResponse(rawData);
      if (tags.isNotEmpty) {
        _lastTagRead = tags.first;
        notifyListeners();
      }
    });
  }

  void _startKeepAlive() {
    _keepAliveTimer?.cancel(); // Cancel any existing timer
    _keepAliveTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_status == BleStatus.connected &&
          _writeCharacteristic != null &&
          !_isInventoryRunning) {
        print("Sending keep-alive ping...");
        _writeCharacteristic!.write(
          GET_BATTERY_LEVEL_COMMAND,
          withoutResponse: false,
        );
      } else if (_status != BleStatus.connected) {
        timer.cancel(); // Stop the timer if not connected
      }
    });
  }

  Future<void> startInventory() async {
    if (_status != BleStatus.connected ||
        _writeCharacteristic == null ||
        _isInventoryRunning)
      return;
    await _writeCharacteristic!.write(
      START_INVENTORY_COMMAND,
      withoutResponse: false,
    );
    _isInventoryRunning = true;
    notifyListeners();
  }

  Future<void> stopInventory() async {
    if (_status != BleStatus.connected ||
        _writeCharacteristic == null ||
        !_isInventoryRunning)
      return;
    await _writeCharacteristic!.write(
      STOP_INVENTORY_COMMAND,
      withoutResponse: false,
    );
    _isInventoryRunning = false;
    notifyListeners();
  }

  void clearLastTag() {
    _lastTagRead = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _keepAliveTimer?.cancel();
    stopScan();
    disconnect();
    _adapterStateSubscription?.cancel();
    super.dispose();
  }
}
