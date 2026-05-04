import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/study_material.dart';
import 'auth_service.dart'; // Ensure you have your token logic here

class MaterialService {
  // Replace with your Django server IP (use 10.0.2.2 for Android Emulator)
  static const String baseUrl = "https://nirmalancc-backend.onrender.com/api";

  /// 1. GET ALL MATERIALS (For Cadets and Officers)
  static Future<List<StudyMaterial>> getMaterials() async {
    final token = await AuthService.getToken();

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/materials/"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => StudyMaterial.fromJson(json)).toList();
      } else {
        print("Error Fetching: ${response.body}");
        return [];
      }
    } catch (e) {
      print("Connection Error: $e");
      return [];
    }
  }

  /// 2. UPLOAD MATERIAL (For Officer)
  static Future<bool> uploadStudyMaterial({
    required String title,
    required String category,
    required File file,
  }) async {
    final token = await AuthService.getToken();

    try {
      // We use MultipartRequest for file uploads
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/materials/"),
      );

      // Add Headers
      request.headers.addAll({
        "Authorization": "Bearer $token",
      });

      // Add Text Fields
      request.fields['title'] = title;
      request.fields['category'] = category;

      // Attach the PDF file
      request.files.add(await http.MultipartFile.fromPath(
        'file',
        file.path,
        filename: file.path.split('/').last,
      ));

      // Send the request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        print("Upload Successful");
        return true;
      } else {
        print("Upload Failed: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Upload Error: $e");
      return false;
    }
  }
}
