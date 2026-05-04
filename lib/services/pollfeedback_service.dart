import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pollfeedback_model.dart';
import 'auth_service.dart';

class EngagementService {
  // CHANGE THIS TO YOUR PC IP IF USING REAL DEVICE
  static const baseUrl = "https://nirmalancc-backend.onrender.com/api";

////////////////////////////////////////////////////////
  /// CREATE POLL
////////////////////////////////////////////////////////

  static Future<void> createPoll(
    String question,
    List<String> options,
  ) async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse("$baseUrl/officer/poll/create/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "question": question,
        "options": options,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to create poll");
    }
  }

////////////////////////////////////////////////////////
  /// FETCH ACTIVE POLLS
////////////////////////////////////////////////////////

  static Future<List<Poll>> fetchPolls() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/polls/active/"),
        headers: {"Authorization": "Bearer $token"},
      );

      print("POLL DEBUG: Status ${response.statusCode}");
      print("POLL DEBUG: Body ${response.body}"); // CHECK THIS IN CONSOLE

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data as List).map((e) => Poll.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print("POLL ERROR: $e"); // This will tell you if the Model crashed
      return [];
    }
  }

  ////////////////////////////////////////////////////////
  /// DELETE POLL
  ////////////////////////////////////////////////////////
  static Future<void> deletePoll(int id) async {
    // 1. Get the token (Crucial for protected routes)
    final token = await AuthService.getToken();

    final response = await http.delete(
      Uri.parse("$baseUrl/officer/polls/$id/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token", // Add the Bearer token
      },
    );

    // Django usually returns 204 No Content for a successful delete
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception("Delete failed: ${response.statusCode}");
    }
  }

  ////////////////////////////////////////////////////////
  /// UPDATE POLL
  ////////////////////////////////////////////////////////
  static Future<void> updatePoll(int id, String newQuestion) async {
    // 1. Get the token
    final token = await AuthService.getToken();

    final response = await http.patch(
      Uri.parse("$baseUrl/officer/polls/$id/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token", // Add the Bearer token
      },
      // 2. Body MUST be jsonEncoded just like your createPoll method
      body: jsonEncode({"question": newQuestion}),
    );

    if (response.statusCode != 200) {
      throw Exception("Update failed: ${response.statusCode}");
    }
  }

////////////////////////////////////////////////////////
  /// FETCH POLL RESULTS (FOR OFFICERS)
////////////////////////////////////////////////////////

  static Future<Map<String, dynamic>> fetchPollResults(int pollId) async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("$baseUrl/officer/poll/results/$pollId/"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load poll results");
    }

    return jsonDecode(response.body);
  }

////////////////////////////////////////////////////////
  /// VOTE POLL (CADETS)
////////////////////////////////////////////////////////

  static Future<void> votePoll(int pollId, int optionId) async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse("$baseUrl/polls/vote/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "poll_id": pollId,
        "option_id": optionId,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to vote poll");
    }
  }

////////////////////////////////////////////////////////
  /// SUBMIT FEEDBACK (CADET)
////////////////////////////////////////////////////////

  static Future<void> submitFeedback(
    String subject,
    String message,
  ) async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse("$baseUrl/cadet/feedback/submit/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "subject": subject,
        "message": message,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to submit feedback");
    }
  }

////////////////////////////////////////////////////////
  /// OFFICER VIEW FEEDBACK
////////////////////////////////////////////////////////

  static Future<List<FeedbackModel>> fetchFeedbacks() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("$baseUrl/officer/feedbacks/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load feedbacks");
    }

    final data = jsonDecode(response.body);

    return (data as List).map((e) => FeedbackModel.fromJson(e)).toList();
  }
}
