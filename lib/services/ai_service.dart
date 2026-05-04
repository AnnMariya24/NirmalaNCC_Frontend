import 'dart:convert';
// import 'dart:io'; // To check Platform
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class AIService {
  // Use 10.0.2.2 for Android Emulator, or your IP for physical devices
  static const String baseUrl = "https://nirmalancc-backend.onrender.com/api";

  static Future<String> askAssistant(String query) async {
    final token = await AuthService.getToken();

    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/ai/chat/"),
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Token $token",
            },
            body: jsonEncode({"query": query}),
          )
          .timeout(const Duration(seconds: 30)); // Give the AI time to think!

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // MATCH THIS TO YOUR DJANGO RESPONSE:
        // In your Django view you sent {"response": ...}
        return data['response'] ?? "The assistant sent an empty reply.";
      } else {
        print("Server Error: ${response.body}");
        return "HQ is busy (Status: ${response.statusCode}). Try again.";
      }
    } catch (e) {
      print("Flutter Error: $e");
      return "Connection error. Make sure your server is running at $baseUrl";
    }
  }
}
