import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/dashboard_model.dart';
import 'auth_service.dart';

class DashboardService {
  /// Base API URL from ApiConfig
  static String get baseUrl => ApiConfig.baseUrl;

  ////////////////////////////////////////////////////////////
  // FETCH DASHBOARD
  ////////////////////////////////////////////////////////////

  static Future<DashboardModel?> fetchDashboard() async {
    try {
      final token = await AuthService.getToken();

      final response = await http.get(
        Uri.parse("$baseUrl/dashboard/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );
      print("RAW JSON: ${response.body}"); // Check your debug console for this!

      print("DASHBOARD STATUS: ${response.statusCode}");
      print("DASHBOARD BODY: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        return DashboardModel.fromJson(decoded);
      }

      return null;
    } catch (e) {
      print("DASHBOARD ERROR: $e");

      return null;
    }
  }
}
