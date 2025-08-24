import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../core/ble/ble_manager.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  bool _isReadyToScan = false;
  String _statusMessage = "Checking permissions...";

  @override
  void initState() {
    super.initState();
    _checkPrerequisites();
  }

  Future<void> _checkPrerequisites() async {
    // 1. Check if Bluetooth is on
    final isBluetoothOn =
        await FlutterBluePlus.adapterState.first == BluetoothAdapterState.on;
    if (!isBluetoothOn) {
      setState(() {
        _statusMessage = "Please turn on Bluetooth.";
      });
      // On Android, this will prompt the user to turn on Bluetooth
      if (Platform.isAndroid) {
        await FlutterBluePlus.turnOn();
      }
      return;
    }

    // 2. Request Permissions
    var statusScan = await Permission.bluetoothScan.request();
    var statusConnect = await Permission.bluetoothConnect.request();
    var statusLocation = await Permission.location.request();

    if (statusScan.isGranted &&
        statusConnect.isGranted &&
        statusLocation.isGranted) {
      setState(() {
        _isReadyToScan = true;
        _statusMessage = "Ready to scan. Press the refresh button.";
      });
    } else {
      setState(() {
        _statusMessage = "Permissions denied. Please enable them in settings.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connect to Reader')),
      body: Consumer<BleManager>(
        builder: (context, bleManager, child) {
          if (bleManager.status == BleStatus.connected) {
            return _buildConnectedView(context, bleManager);
          }
          if (!_isReadyToScan) {
            return _buildPermissionView();
          }
          return _buildScanningView(context, bleManager);
        },
      ),
      floatingActionButton: Consumer<BleManager>(
        builder: (context, bleManager, child) {
          final isScanning = bleManager.status == BleStatus.scanning;
          return FloatingActionButton(
            onPressed: (isScanning || !_isReadyToScan)
                ? null
                : () => bleManager.startScan(),
            backgroundColor: (isScanning || !_isReadyToScan)
                ? Colors.grey
                : Colors.green,
            child: isScanning
                ? const CircularProgressIndicator(color: Colors.white)
                : const Icon(Icons.refresh),
          );
        },
      ),
    );
  }

  Widget _buildPermissionView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shield_outlined, size: 80, color: Colors.orange),
          const SizedBox(height: 16),
          Text(_statusMessage, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _checkPrerequisites,
            child: const Text("Retry Checks"),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedView(BuildContext context, BleManager bleManager) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 80),
          const SizedBox(height: 16),
          Text('Connected to', style: Theme.of(context).textTheme.titleLarge),
          Text(
            bleManager.connectedDevice?.platformName ?? 'Unknown Device',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          // --- THIS IS THE NEW DISCONNECT BUTTON ---
          ElevatedButton(
            onPressed: () => bleManager.disconnect(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, // Make it stand out
              foregroundColor: Colors.white,
            ),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
  }

  Widget _buildScanningView(BuildContext context, BleManager bleManager) {
    return Column(
      children: [
        if (bleManager.status == BleStatus.connecting)
          const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            bleManager.status == BleStatus.scanning
                ? 'Scanning for devices...'
                : _statusMessage,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: bleManager.scanResults.length,
            itemBuilder: (context, index) {
              final result = bleManager.scanResults[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: const Icon(Icons.bluetooth),
                  title: Text(
                    result.device.platformName.isNotEmpty
                        ? result.device.platformName
                        : 'Unknown Device',
                  ),
                  subtitle: Text(result.device.remoteId.toString()),
                  trailing: Text('${result.rssi} dBm'),
                  onTap: bleManager.status == BleStatus.connecting
                      ? null
                      : () => bleManager.connect(result.device),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
