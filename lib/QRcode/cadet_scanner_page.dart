import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CadetScannerPage extends StatefulWidget {
  const CadetScannerPage({super.key});

  @override
  _CadetScannerPageState createState() => _CadetScannerPageState();
}

class _CadetScannerPageState extends State<CadetScannerPage> {
  bool isScanning = true;

  // Function to send the scanned UUID to your Django Backend
  Future<void> submitAttendance(String qrCode) async {
    setState(() => isScanning = false); // Pause scanning

    try {
      // Use 10.0.2.2 for Android Emulator, or your Laptop's IP for real devices
      final url = Uri.parse('http://10.0.2.2:8000/api/qr/scan/');

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization":
              "Bearer YOUR_JWT_TOKEN_HERE", // Replace with your actual auth logic
        },
        body: jsonEncode({"qr_code": qrCode}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        _showResultDialog("Success", data['message'], Colors.green);
      } else {
        _showResultDialog("Error", data['error'] ?? "Scan failed", Colors.red);
      }
    } catch (e) {
      _showResultDialog(
          "Connection Error", "Could not reach server.", Colors.orange);
    }
  }

  void _showResultDialog(String title, String message, Color color) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title, style: TextStyle(color: color)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => isScanning = true); // Resume scanning
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Attendance")),
      body: Stack(
        children: [
          MobileScanner(
            controller: MobileScannerController(
              detectionSpeed: DetectionSpeed.noDuplicates,
              facing: CameraFacing.back,
            ),
            onDetect: (capture) {
              if (isScanning) {
                final List<Barcode> barcodes = capture.barcodes;
                if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                  final String code = barcodes.first.rawValue!;
                  submitAttendance(code);
                }
              }
            },
          ),
          // Overlay UI to guide the user
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "Align QR Code within the frame",
                style: TextStyle(
                    color: Colors.white, backgroundColor: Colors.black54),
              ),
            ),
          )
        ],
      ),
    );
  }
}
