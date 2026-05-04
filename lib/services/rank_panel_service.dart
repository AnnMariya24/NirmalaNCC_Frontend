import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class RankPanelService {
  static String baseUrl = "https://nirmalancc-backend.onrender.com/api/";

  // ✅ FETCH RANKS
  static Future<List> fetchRanks() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("${baseUrl}officer/ranks/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load ranks");
    }
  }

  // ✅ FETCH CADETS
  static Future<List> fetchCadets() async {
    try {
      final token = await AuthService.getToken();
      final url = "${baseUrl}officer/cadet/"; // Ensure baseUrl ends with /api/

      debugPrint("Fetching Cadets from: $url");

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        debugPrint("Server Error: ${response.statusCode} - ${response.body}");
        return []; // Return empty list instead of throwing to prevent red screen
      }
    } catch (e) {
      debugPrint("Network Error: $e");
      return [];
    }
  }

  // ✅ CREATE RANK PANEL
  static Future<bool> createRankPanel({
    required int cadetId,
    required int rankId,
    required int year,
  }) async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse("${baseUrl}officer/rank-panel/create/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "cadet": cadetId,
        "rank": rankId,
        "year": year,
      }),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }

  // ✅ FETCH RANK PANEL
  static Future<List> fetchRankPanel(int year) async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("${baseUrl}officer/rank-panel/?year=$year"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load rank panel");
    }
  }

  // ✅ SET VACANCY
  static Future<bool> setVacancy({
    required int rankId,
    required int year,
    required int vacancy,
  }) async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse("${baseUrl}officer/rank-vacancy/set/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "rank": rankId,
        "year": year,
        "vacancy": vacancy,
      }),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }

  // Fetch RankVacancy objects (NOT RankPanel)
  static Future<List> fetchVacancies(int year) async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("${baseUrl}officer/rank-vacancy/?year=$year"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  // UPDATE
  static Future<bool> updateVacancy(
      {required int id, required int vacancy}) async {
    final token = await AuthService.getToken();
    final response = await http.put(
      Uri.parse(
          "${baseUrl}officer/rank-vacancy/$id/"), // URL must end with /id/
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({"vacancy": vacancy}),
    );
    return response.statusCode == 200;
  }

  // DELETE
  static Future<bool> deleteVacancy(int id) async {
    final token = await AuthService.getToken();
    final response = await http.delete(
      Uri.parse("${baseUrl}officer/rank-vacancy/$id/"),
      headers: {"Authorization": "Bearer $token"},
    );
    return response.statusCode == 204;
  }

  static Future<List> fetchRankAvailability(int year) async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("${baseUrl}officer/rank-availability/?year=$year"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<bool> resetPanel(int year) async {
    final token = await AuthService.getToken();
    final response = await http.delete(
      Uri.parse("${baseUrl}reset-rank-panel/?year=$year"),
      headers: {"Authorization": "Bearer $token"},
    );
    return response.statusCode == 200;
  }
}
