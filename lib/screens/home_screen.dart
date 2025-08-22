import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/ble/ble_manager.dart';
import '../widgets/dashboard_icon.dart';
import 'connect_screen.dart';
import 'scan_tag_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch the BleManager for status changes
    final bleManager = context.watch<BleManager>();
    final isConnected = bleManager.status == BleStatus.connected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RFID Dashboard'),
        actions: [
          // Show a connection status icon in the AppBar
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Icon(
              isConnected
                  ? Icons.bluetooth_connected
                  : Icons.bluetooth_disabled,
              color: isConnected ? Colors.white : Colors.white54,
            ),
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          DashboardIcon(
            icon: Icons.bluetooth,
            label: isConnected ? 'Reader Connected' : 'Connect Reader',
            color: isConnected ? Colors.blue : Colors.grey,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ConnectScreen()),
              );
            },
          ),
          DashboardIcon(
            icon: Icons.qr_code_scanner,
            label: 'Scan Tag',
            // Only enable the scan button if connected
            isEnabled: isConnected,
            onTap: () {
              if (isConnected) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScanTagScreen()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please connect to a reader first.'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
          ),
          // You can add more dashboard items here
        ],
      ),
    );
  }
}
