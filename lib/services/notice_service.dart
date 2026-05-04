import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class NoticeService {
  static String baseUrl = "https://nirmalancc-backend.onrender.com/api/";

////////////////////////////////////////////////////////////
// CREATE NOTICE
////////////////////////////////////////////////////////////

  static Future<void> createNotice({
    required String title,
    required String message,
    required String priority,
    required String targetRole,
    File? file,
  }) async {
    final token = await AuthService.getToken();

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("${baseUrl}officer/notice/create/"),
    );

    request.headers["Authorization"] = "Bearer $token";

    request.fields["title"] = title;
    request.fields["message"] = message;
    request.fields["priority"] = priority;
    request.fields["target_role"] = targetRole;

    if (file != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          "attachment",
          file.path,
        ),
      );
    }

    var response = await request.send();

    var responseBody = await response.stream.bytesToString();

    print("STATUS: ${response.statusCode}");
    print("BODY: $responseBody");

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(responseBody);
    }
  }

////////////////////////////////////////////////////////////
// FETCH NOTICES
////////////////////////////////////////////////////////////

  static Future<List> fetchNotices() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("${baseUrl}notice/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load notices");
    }
  }

////////////////////////////////////////////////////////////
// FETCH NOTIFICATIONS
////////////////////////////////////////////////////////////

  static Future<List> fetchNotifications() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("${baseUrl}notifications/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load notifications");
    }
  }

  static Future<int> getUnreadNotificationCount() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("${baseUrl}notifications/unread-count/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["unread_count"];
    } else {
      throw Exception("Failed to load unread count");
    }
  }
////////////////////////////////////////////////////////////
// MARK NOTIFICATION AS READ
////////////////////////////////////////////////////////////

  static Future<void> markNotificationRead(int id) async {
    final token = await AuthService.getToken();

    final response = await http.patch(
      Uri.parse("${baseUrl}notifications/read/$id/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to mark notification as read");
    }
  }

  ////////////////////////////////////////////////////////////
  /// DELETE NOTIFICATION BATCH (By Group ID)
  ////////////////////////////////////////////////////////////

  static Future<void> deleteNotificationGroup(String groupId) async {
    final token = await AuthService.getToken();

    // Ensure your Django backend has a matching URL pattern:
    // path('notifications/delete-group/<str:group_id>/', DeleteNotificationGroupView.as_view()),
    final response = await http.delete(
      Uri.parse("${baseUrl}officer/notifications/delete-group/$groupId/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Status: ${response.statusCode} - ${response.body}");
     
    }
  }

  ////////////////////////////////////////////////////////////
  /// UPDATE NOTIFICATION BATCH
  ////////////////////////////////////////////////////////////

  static Future<void> updateNotificationGroup({
    required String groupId,
    required String title,
    required String message,
  }) async {
    final token = await AuthService.getToken();

    final response = await http.put(
      Uri.parse("${baseUrl}officer/notifications/update-group/$groupId/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "title": title,
        "message": message,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update notification batch");
    }
  }
  ////////////////////////////////////////////////////////////
  /// GET OFFICER NOTICES
////////////////////////////////////////////////////////////

  static Future<List> fetchOfficerNotices() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("${baseUrl}officer/notices/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load notices");
    }
  }

////////////////////////////////////////////////////////////
  /// DELETE NOTICE
////////////////////////////////////////////////////////////

  static Future deleteNotice(int id) async {
    final token = await AuthService.getToken();

    final response = await http.delete(
      Uri.parse("${baseUrl}officer/notice/$id/delete/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to delete notice");
    }
  }

////////////////////////////////////////////////////////////
  /// UPDATE NOTICE
////////////////////////////////////////////////////////////

  static Future updateNotice({
    required int id,
    required String title,
    required String message,
    required String priority,
    required String targetRole,
  }) async {
    final token = await AuthService.getToken();

    final response = await http.put(
      Uri.parse("${baseUrl}officer/notice/$id/update/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "title": title,
        "message": message,
        "priority": priority,
        "target_role": targetRole,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update notice");
    }
  }

  static Future<void> deleteNoticeGroup(String groupId) async {}
}
