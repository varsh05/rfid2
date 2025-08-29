import 'package:flutter/material.dart';
import '../core/ble/ble_manager.dart'; // Make sure this path is correct

class ScanTagScreen extends StatefulWidget {
  const ScanTagScreen({super.key});

  @override
  State<ScanTagScreen> createState() => _ScanTagScreenState();
}

class _ScanTagScreenState extends State<ScanTagScreen> {
  final BleManager _bleManager = BleManager();
  final List<String> _scannedTags = [];
  bool _isScanning = false;

  @override
  void dispose() {
    // Ensure scanning is stopped when the screen is closed to save battery
    _bleManager.stopScan();
    super.dispose();
  }

  // Toggles the scanning state
  void _toggleScan() {
    if (_isScanning) {
      _bleManager.stopScan();
    } else {
      // Clear the list when starting a new scan session
      setState(() {
        _scannedTags.clear();
      });
      _bleManager.startScan();
    }
    setState(() {
      _isScanning = !_isScanning;
    });
  }

  // Shows a dialog for the user to input data and write it to the selected tag
  void _showWriteDialog(String epc) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Write Data to Tag'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tag ID: $epc',
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Enter Tree Data (e.g., Oak-123)',
                ),
                autofocus: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final String data = controller.text;
                if (data.isNotEmpty) {
                  bool success = await _bleManager.writeDataToTag(epc, data);
                  Navigator.pop(context); // Close the dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Successfully wrote data!'
                            : 'Failed to write data.',
                      ),
                      backgroundColor: success ? Colors.teal : Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Write'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RFID Tree Tagger'),
        backgroundColor: Colors.brown,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _toggleScan,
              icon: Icon(
                _isScanning ? Icons.stop_circle_outlined : Icons.track_changes,
              ),
              label: Text(_isScanning ? 'Stop Scanning' : 'Start Scanning'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: _isScanning ? Colors.redAccent : Colors.green,
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<String>(
              stream: _bleManager.tagStream,
              builder: (context, snapshot) {
                // If a new tag is received, add it to the list (if it's not a duplicate)
                if (snapshot.hasData &&
                    !_scannedTags.contains(snapshot.data!)) {
                  // Use WidgetsBinding to avoid calling setState during a build
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      // Check if the widget is still in the tree
                      setState(() {
                        _scannedTags.insert(
                          0,
                          snapshot.data!,
                        ); // Add new tags to the top
                      });
                    }
                  });
                }

                if (_scannedTags.isEmpty) {
                  return Center(
                    child: Text(
                      _isScanning
                          ? 'Scanning for tags...'
                          : 'Press "Start Scanning" to begin.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  );
                }

                // Display the list of unique scanned tags
                return ListView.builder(
                  itemCount: _scannedTags.length,
                  itemBuilder: (context, index) {
                    final epc = _scannedTags[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      elevation: 3,
                      child: ListTile(
                        leading: const Icon(Icons.memory, color: Colors.brown),
                        title: Text(epc),
                        subtitle: const Text('Tap to write data'),
                        trailing: const Icon(
                          Icons.edit,
                          color: Colors.blueAccent,
                        ),
                        onTap: () => _showWriteDialog(epc),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
