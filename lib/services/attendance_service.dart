import '../models/attendance_model.dart';
import '../services/api_service.dart';

class AttendanceService {
  ////////////////////////////////////////////////////////////
  // FETCH CADETS
  ////////////////////////////////////////////////////////////

  static Future<List<dynamic>> fetchCadets({
    required String division,
    required String trainingYear,
  }) async {
    final response = await ApiService.get(
      "/officer/attendance/cadets/?division=$division&training_year=$trainingYear",
    );

    if (response == null) {
      return [];
    }

    return response["cadets"] ?? [];
  }

  ////////////////////////////////////////////////////////////
  // SUBMIT ATTENDANCE
  ////////////////////////////////////////////////////////////

  static Future<bool> submitAttendance({
    required int activityId,
    required DateTime date,
    required List<Map<String, dynamic>> records,
  }) async {
    final response = await ApiService.post(
      "/officer/attendance/mark/",
      {
        "activity": activityId,
        "date": date.toIso8601String().split("T")[0],
        "records": records,
      },
    );

    return response != null;
  }

  ////////////////////////////////////////////////////////////
  // CADET ATTENDANCE ANALYTICS (NEW)
  ////////////////////////////////////////////////////////////

  static Future<Map<String, dynamic>> fetchMyAttendanceAnalytics({
    int? year,
    int? month,
    String? date,
  }) async {
    // Build the query string dynamically
    String query = "";
    List<String> params = [];

    if (year != null) params.add("year=$year");
    if (month != null) params.add("month=$month");
    if (date != null) params.add("date=$date");

    if (params.isNotEmpty) {
      query = "?${params.join("&")}";
    }

    final response = await ApiService.get("/cadet/attendance-stats/$query");

    if (response == null) {
      return {"percentage": 0.0, "present": 0, "absent": 0, "logs": []};
    }

    return response;
  }

  ////////////////////////////////////////////////////////////
  // FETCH TOTAL ATTENDANCE SUMMARY (For Officers)
  ////////////////////////////////////////////////////////////

  static Future<List<dynamic>> fetchAttendanceSummary({
    required String trainingYear,
  }) async {
    // This calls a specific endpoint designed to calculate percentages
    final response = await ApiService.get(
      "/officer/attendance/summary/?training_year=$trainingYear",
    );

    if (response == null) return [];

    // Expecting a list of cadets with their 'percentage' and 'total_present'
    return response["summary"] ?? [];
  }

  static Future<Map<String, dynamic>> getCadetAttendance(int cadetId) async {
    try {
      final response =
          await ApiService.get('/api/officer/attendance/cadet/$cadetId/');

      if (response != null) {
        // Map the raw list into a list of our new Model objects
        final List<dynamic> historyData = response['history'] ?? [];
        List<AttendanceHistory> historyList = historyData
            .map((item) => AttendanceHistory.fromJson(item))
            .toList();

        return {
          "percentage": (response['percentage'] ?? 0.0).toDouble(),
          "total_sessions": response['total_sessions'] ?? 0,
          "history": historyList, // This is now List<AttendanceHistory>
        };
      }
      throw Exception("No data found");
    } catch (e) {
      print("Service Error: $e");
      rethrow;
    }
  }

  // =========================================================
  // 🔹 CADet: GET OWN ATTENDANCE (TOKEN HANDLED IN API SERVICE)
  // =========================================================

  static Future<Map<String, dynamic>> getMyAttendance() async {
    final response = await ApiService.get(
      "/cadet/attendance-stats/",
    );

    if (response == null) {
      return {
        "percentage": 0,
        "total_sessions": 0,
        "history": [],
      };
    }

    return response;
  }
  // =========================================================
  // 🔹 CADet: ATTENDANCE HISTORY
  // =========================================================

  static Future<List<dynamic>> getMyHistory() async {
    final response = await ApiService.get(
      "/attendance/history/",
    );

    if (response == null) {
      return [];
    }

    return response["history"] ?? [];
  }
}
