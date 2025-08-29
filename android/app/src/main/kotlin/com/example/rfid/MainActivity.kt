package com.example.rfid

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

// Import the necessary classes from the vendor's SDK
import com.handheld.uhfr.UHFManager
import com.handheld.uhfr.UHFReader

class MainActivity: FlutterActivity() {
    // Define unique names for your channels to avoid conflicts.
    private val METHOD_CHANNEL = "com.example.rfid/method"
    private val EVENT_CHANNEL = "com.example.rfid/event"

    // Lazily initialize the UHFManager from the SDK.
    private val uhfManager: UHFManager by lazy {
        UHFManager.getInstance()
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // --- MethodChannel: For sending commands from Flutter to Android ---
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler {
            call, result ->
            when (call.method) {
                "startScan" -> {
                    uhfManager.startInventory(1, 0) // Start continuous scan
                    result.success("Scan successfully started")
                }
                "stopScan" -> {
                    uhfManager.stopInventory() // Stop the scan
                    result.success("Scan successfully stopped")
                }
                "writeData" -> {
                    // Arguments received from Flutter
                    val epc: String? = call.argument("epc")
                    val data: String? = call.argument("data")

                    if (epc == null || data == null) {
                        result.error("INVALID_ARGS", "EPC or data is null.", null)
                        return@setMethodCallHandler
                    }

                    // SDK function to write data to the tag's USER memory bank
                    val success = uhfManager.writeData(1, epc, 2, 0, data.length, data)

                    if (success) {
                        result.success(true)
                    } else {
                        result.error("WRITE_FAILED", "Failed to write data to the tag.", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        // --- EventChannel: For streaming tag data from Android to Flutter ---
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(args: Any?, events: EventChannel.EventSink) {
                    // Set up the SDK's listener when Flutter starts listening
                    uhfManager.setUHFInventoryCallback(object : UHFReader.UHFInventoryCallback {
                        override fun onInventory(tag: String?, rssi: Double, tid: String?) {
                            // Switch to the main UI thread to send data back to Flutter
                            runOnUiThread {
                                events.success(tag) // Send the tag ID (EPC) to Flutter
                            }
                        }
                    })
                }

                override fun onCancel(args: Any?) {
                    // Clean up the listener when Flutter stops listening
                    uhfManager.setUHFInventoryCallback(null)
                }
            }
        )
    }
}