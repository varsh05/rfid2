import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/ble/ble_manager.dart';
import '../core/models/tag_data.dart';
import 'tag_data_entry_screen.dart';

class ScanTagScreen extends StatefulWidget {
  const ScanTagScreen({super.key});

  @override
  State<ScanTagScreen> createState() => _ScanTagScreenState();
}

class _ScanTagScreenState extends State<ScanTagScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BleManager>(context, listen: false).clearLastTag();
    });
  }

  // Ensure we stop scanning when leaving the screen
  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Use a try-catch in case the manager is already disposed
      try {
        Provider.of<BleManager>(context, listen: false).stopInventory();
      } catch (e) {
        print("Could not stop inventory on dispose: $e");
      }
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Tree Tag')),
      body: Center(
        child: Consumer<BleManager>(
          builder: (context, bleManager, child) {
            final scannedTag = bleManager.lastTagRead;

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (scannedTag != null)
                  Card(
                    elevation: 4,
                    margin: const EdgeInsets.all(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            'Tag Found!',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            scannedTag.epc,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontFamily: 'monospace'),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'RSSI: ${scannedTag.rssi} dBm',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      'Press "Start Scan" and point the reader at a tag.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () {
                    if (bleManager.isInventoryRunning) {
                      bleManager.stopInventory();
                    } else {
                      bleManager.startInventory();
                    }
                  },
                  icon: Icon(
                    bleManager.isInventoryRunning
                        ? Icons.stop
                        : Icons.play_arrow,
                  ),
                  label: Text(
                    bleManager.isInventoryRunning ? 'Stop Scan' : 'Start Scan',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    backgroundColor: bleManager.isInventoryRunning
                        ? Colors.red
                        : Colors.green,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: scannedTag == null
                      ? null
                      : () {
                          bleManager.stopInventory();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TagDataEntryScreen(tagData: scannedTag),
                            ),
                          );
                        },
                  child: const Text('Enter Tag Details'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
