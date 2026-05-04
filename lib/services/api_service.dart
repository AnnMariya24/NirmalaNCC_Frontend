import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';

import 'auth_service.dart';

class ApiService {
  static const String baseUrl = "https://nirmalancc-backend.onrender.com/api";

  ////////////////////////////////////////////////////////////
  // REGISTER
  ////////////////////////////////////////////////////////////

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/register/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {"success": true};
      }

      return {
        "success": false,
        "message": data["detail"] ?? data["message"] ?? "Registration failed."
      };
    } catch (e) {
      return {"success": false, "message": "Network error."};
    }
  }

  ////////////////////////////////////////////////////////////
  // LOGIN
  ////////////////////////////////////////////////////////////

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "token": data["access"],
          "role": data["role"],
          "is_approved": data["is_approved"],
          "profile_completed": data["profile_completed"],
        };
      }

      return {
        "success": false,
        "message":
            data["detail"] ?? data["message"] ?? "Invalid email or password..."
      };
    } catch (e) {
      return {
        "success": false,
        "message": "Network error.Unable to access server at the moment"
      };
    }
  }

  ////////////////////////////////////////////////////////////
  // COMPLETE PROFILE
  ////////////////////////////////////////////////////////////

  static Future<bool> completeProfile() async {
    try {
      final token = await AuthService.getToken();

      if (token == null) return false;

      final response = await http.post(
        Uri.parse("$baseUrl/complete-profile/"),
        headers: {
          "Authorization": "Bearer $token",
        },
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("COMPLETE PROFILE ERROR: $e");
      return false;
    }
  }

  ////////////////////////////////////////////////////////////
  // SUBMIT PROFILE SECTION
  ////////////////////////////////////////////////////////////

  static Future<bool> submitFullSection({
    required int step,
    required Map<String, dynamic> data,
    File? image,
    List<PlatformFile>? documents,
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) return false;

      String endpoint = "";

      switch (step) {
        case 0:
          endpoint = "/profile/cadet/";
          break;

        case 1:
          endpoint = "/profile/personal/";
          break;

        case 2:
          endpoint = "/profile/academic/";
          break;

        case 3:
          endpoint = "/profile/bank/";
          break;

        case 4:
          endpoint = "/profile/identity/";
          break;

        case 5:
          endpoint = "/profile/medical/";
          break;

        case 6:
          endpoint = "/profile/document/";
          break;

        default:
          return false;
      }

      final uri = Uri.parse("$baseUrl$endpoint");

      //////////////////////////////////////////////////////
      // DOCUMENT UPLOAD
      //////////////////////////////////////////////////////

      if (step == 6 && documents != null && documents.isNotEmpty) {
        for (var doc in documents) {
          final docType = data[doc.name];
          if (docType == null) continue;

          final request = http.MultipartRequest("POST", uri);

          request.headers["Authorization"] = "Bearer $token";
          request.fields["document_type"] = docType.toString();

          request.files.add(
            http.MultipartFile.fromBytes(
              "file",
              doc.bytes!,
              filename: doc.name,
            ),
          );

          final response = await request.send();

          if (response.statusCode != 200 && response.statusCode != 201) {
            return false;
          }
        }

        return true;
      }

      //////////////////////////////////////////////////////
      // NORMAL PROFILE DATA
      //////////////////////////////////////////////////////

      final request = http.MultipartRequest("PUT", uri);

      request.headers["Authorization"] = "Bearer $token";

      data.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      if (step == 0 && image != null) {
        final bytes = await image.readAsBytes();

        request.files.add(
          http.MultipartFile.fromBytes(
            "profile_photo",
            bytes,
            filename: image.path.split("/").last,
          ),
        );
      }

      final response = await request.send();

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("API ERROR: $e");
      return false;
    }
  }

  ////////////////////////////////////////////////////////////
  // GENERIC GET
  ////////////////////////////////////////////////////////////

  static Future<dynamic> get(String endpoint) async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse("$baseUrl$endpoint"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    print("GET STATUS: ${response.statusCode}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("GET request failed");
  }

  ////////////////////////////////////////////////////////////
  // GENERIC POST
  ////////////////////////////////////////////////////////////

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse("$baseUrl$endpoint"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(data),
    );

    print("POST URL: $endpoint");
    print("POST DATA: $data");
    print("POST STATUS: ${response.statusCode}");
    print("POST BODY: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    // show actual backend error
    throw Exception(
      "POST failed (${response.statusCode}): ${response.body}",
    );
  }

  static Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final token = await AuthService.getToken();

    final response = await http.put(
      Uri.parse("$baseUrl$endpoint"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(data),
    );

    print("PUT STATUS: ${response.statusCode}");
    print("PUT BODY: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 204) {
      return jsonDecode(response.body);
    }

    throw Exception("PUT request failed");
  }

  static Future<dynamic> delete(String endpoint) async {
    final token = await AuthService.getToken();

    final response = await http.delete(
      Uri.parse("$baseUrl$endpoint"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    print("DELETE STATUS: ${response.statusCode}");
    print("DELETE BODY: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    }

    throw Exception("DELETE request failed");
  }
}
