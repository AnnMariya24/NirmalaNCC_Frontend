// services/report_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
// Assuming your base API handler
import 'auth_service.dart'; // Assuming you have an AuthService to get the token

class ReportService {
  static const String baseUrl = "https://nirmalancc-backend.onrender.com/api";

  static Future<bool> uploadReport({
    required String title,
    required String reportType,
    required String location,
    required String eventDate, // Format: YYYY-MM-DD
    required File file,
  }) async {
    final token = await AuthService.getToken();
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/reports/"),
    );

    request.headers['Authorization'] = 'Bearer $token';

    // Add text fields
    request.fields['title'] = title;
    request.fields['report_type'] = reportType;
    request.fields['location'] = location;
    request.fields['event_date'] = eventDate;

    // Add the file
    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path,
        contentType: http.MediaType(
            'application', 'pdf'), // Or 'application/msword' for .doc
      ),
    );

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    return response.statusCode == 201;
  }

  static Future<List<dynamic>> getReports() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/reports/"),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return [];
    }
  }

  static Future<List<dynamic>> getOfficerReports() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/officer/reports/"), // Matches your Django urls.py
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("Error fetching officer reports: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Exception in getOfficerReports: $e");
      return [];
    }
  }

  // NEW: Update report status (Approve/Reject)
  static Future<bool> updateReportStatus({
    required int reportId,
    required String status,
    required String remarks,
  }) async {
    try {
      final token = await AuthService.getToken();

      // MATCHING YOUR DJANGO URL: 'reports/<int:pk>/review/'
      final String url = "$baseUrl/officer/reports/$reportId/review/";

      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'status': status,
          'officer_remarks': remarks,
        }),
      );

      if (response.statusCode == 200) {
        print("✅ Report status updated to $status");
        return true;
      } else {
        print("❌ Failed: ${response.statusCode} - ${response.body}");
        return false;
      }
    } catch (e) {
      print("❌ Exception: $e");
      return false;
    }
  }
}
