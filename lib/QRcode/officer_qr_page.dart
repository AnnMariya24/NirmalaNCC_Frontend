import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class OfficerQRPage extends StatefulWidget {
  const OfficerQRPage({super.key});

  @override
  _OfficerQRPageState createState() => _OfficerQRPageState();
}

class _OfficerQRPageState extends State<OfficerQRPage> {
  String qrData = ""; // This will hold the UUID from Django
  bool isLoading = false;

  Future<void> generateAttendanceQR() async {
    setState(() => isLoading = true);

    try {
      // Replace with your Laptop's IP address  if testing on a real phone
      final url =
          Uri.parse('https://nirmalancc-backend.onrender.com/api/qr/generate/');

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "activity": 1, // Demo Activity ID
          "valid_until":
              DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        setState(() {
          qrData = data['qr_code'];
        });
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Officer QR Generator")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (qrData.isNotEmpty)
              QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 250.0,
                backgroundColor: Colors.white,
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : generateAttendanceQR,
              child: Text(isLoading ? "Generating..." : "Generate QR Code"),
            ),
            if (qrData.isNotEmpty)
              Text("UUID: $qrData", style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
