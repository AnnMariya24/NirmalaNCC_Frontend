import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ncc_app/services/api_service.dart';

import '../config/api_config.dart';
import 'auth_service.dart';

class OfficerService {
  /// Base API URL
  static String get baseUrl => ApiConfig.baseUrl;

  ////////////////////////////////////////////////////////////
  // OFFICER DASHBOARD STATS
  ////////////////////////////////////////////////////////////

  static Future<Map<String, dynamic>> fetchStats() async {
    try {
      final token = await AuthService.getToken();

      final response = await http.get(
        Uri.parse("$baseUrl/officer/dashboard/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("OFFICER DASHBOARD STATUS: ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        // Return the full map which now includes:
        // total_cadets, approved_cadets, pending_cadets,
        // new_feedbacks, total_reports, total_3_year_strength,
        // and active_years_breakdown (Map)
        return data;
      }

      return {};
    } catch (e) {
      print("DASHBOARD ERROR: $e");
      return {};
    }
  }

  ////////////////////////////////////////////////////////////
  // FETCH APPROVED CADETS
  ////////////////////////////////////////////////////////////

  static Future<List> fetchCadets({
    String trainingYear = "",
    String division = "",
    String search = "",
  }) async {
    try {
      final token = await AuthService.getToken();

      final uri = Uri.parse("$baseUrl/officer/cadets/").replace(
        queryParameters: {
          if (trainingYear.isNotEmpty) "training_year": trainingYear,
          if (division.isNotEmpty) "division": division,
          if (search.isNotEmpty) "search": search,
        },
      );

      final response = await http.get(
        uri,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("CADETS STATUS: ${response.statusCode}");
      print("CADETS BODY: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        return data["cadets"] ?? [];
      }

      return [];
    } catch (e) {
      print("FETCH CADETS ERROR: $e");

      return [];
    }
  }

  ////////////////////////////////////////////////////////////
  // FETCH PENDING CADETS
  ////////////////////////////////////////////////////////////

  static Future<List> fetchPendingCadets() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("$baseUrl/officer/cadets/pending/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    print("PENDING CADETS STATUS: ${response.statusCode}");
    print("PENDING CADETS BODY: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["cadets"] ?? [];
    }

    return [];
  }

  ////////////////////////////////////////////////////////////
  // APPROVE CADET
  ////////////////////////////////////////////////////////////

  static Future<bool> approveCadet(int cadetId) async {
    try {
      final token = await AuthService.getToken();

      final response = await http.post(
        Uri.parse("$baseUrl/officer/cadets/$cadetId/approve/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("APPROVE STATUS: ${response.statusCode}");

      return response.statusCode == 200;
    } catch (e) {
      print("APPROVE ERROR: $e");

      return false;
    }
  }

  ////////////////////////////////////////////////////////////
  // REJECT CADET
  ////////////////////////////////////////////////////////////

  static Future<bool> rejectCadet(int cadetId) async {
    try {
      final token = await AuthService.getToken();

      final response = await http.delete(
        Uri.parse("$baseUrl/officer/cadets/$cadetId/reject/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("REJECT STATUS: ${response.statusCode}");

      return response.statusCode == 200;
    } catch (e) {
      print("REJECT ERROR: $e");

      return false;
    }
  }

  static Future<List> fetchAttendanceCadets({
    required String trainingYear,
    required String division,
  }) async {
    final response = await ApiService.get(
        "/officer/attendance/cadets/?training_year=$trainingYear&division=$division");

    return response["cadets"] ?? [];
  }

  static Future<void> markAttendance(List records) async {
    await ApiService.post(
      "/officer/attendance/mark/",
      {"records": records},
    );
  }
}
