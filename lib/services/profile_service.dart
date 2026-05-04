// services/profile_service.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/full_profile_model.dart';
import '../models/officer_cadet_model.dart';
import 'auth_service.dart';

class ProfileService {
  /// Base API URL from ApiConfig
  static String get baseUrl => ApiConfig.baseUrl;

  ////////////////////////////////////////////////////////////////
  // FETCH FULL PROFILE (CADET SELF PROFILE)
  ////////////////////////////////////////////////////////////////

  static Future<FullProfileModel?> fetchFullProfile() async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        print("No token found");
        return null;
      }

      final response = await http.get(
        Uri.parse("$baseUrl/profile/full/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("PROFILE STATUS: ${response.statusCode}");
      print("PROFILE BODY: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return FullProfileModel.fromJson(decoded);
      }

      if (response.statusCode == 401) {
        print("Unauthorized - token expired");
      }

      return null;
    } catch (e) {
      print("PROFILE ERROR: $e");
      return null;
    }
  }

  ////////////////////////////////////////////////////////////////
  // UPDATE PERSONAL DETAILS
  ////////////////////////////////////////////////////////////////

  static Future<bool> updatePersonalDetails(Map<String, dynamic> data) async {
    try {
      final token = await AuthService.getToken();

      final response = await http.patch(
        Uri.parse("$baseUrl/profile/personal/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(data),
      );

      print("PERSONAL UPDATE: ${response.statusCode}");
      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print("PERSONAL UPDATE ERROR: $e");
      return false;
    }
  }

  ////////////////////////////////////////////////////////////////
  // UPDATE ACADEMIC DETAILS
  ////////////////////////////////////////////////////////////////

  static Future<bool> updateAcademicDetails(Map<String, dynamic> data) async {
    try {
      final token = await AuthService.getToken();

      final response = await http.patch(
        Uri.parse("$baseUrl/profile/academic/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(data),
      );

      print("ACADEMIC UPDATE: ${response.statusCode}");
      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print("ACADEMIC UPDATE ERROR: $e");
      return false;
    }
  }

  ////////////////////////////////////////////////////////////////
  // UPDATE BANK DETAILS
  ////////////////////////////////////////////////////////////////

  static Future<bool> updateBankDetails(Map<String, dynamic> data) async {
    try {
      final token = await AuthService.getToken();

      final response = await http.patch(
        Uri.parse("$baseUrl/profile/bank/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(data),
      );

      print("BANK UPDATE: ${response.statusCode}");
      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print("BANK UPDATE ERROR: $e");
      return false;
    }
  }

  ////////////////////////////////////////////////////////////////
  // UPDATE IDENTITY DETAILS
  ////////////////////////////////////////////////////////////////

  static Future<bool> updateIdentityDetails(Map<String, dynamic> data) async {
    try {
      final token = await AuthService.getToken();

      final response = await http.patch(
        Uri.parse("$baseUrl/profile/identity/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(data),
      );

      print("IDENTITY UPDATE: ${response.statusCode}");
      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print("IDENTITY UPDATE ERROR: $e");
      return false;
    }
  }

  ////////////////////////////////////////////////////////////////
  // UPDATE MEDICAL DETAILS
  ////////////////////////////////////////////////////////////////

  static Future<bool> updateMedicalDetails(Map<String, dynamic> data) async {
    try {
      final token = await AuthService.getToken();

      final response = await http.patch(
        Uri.parse("$baseUrl/profile/medical/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(data),
      );

      print("MEDICAL UPDATE: ${response.statusCode}");
      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print("MEDICAL UPDATE ERROR: $e");
      return false;
    }
  }

  ////////////////////////////////////////////////////////////////
  // UPLOAD PROFILE PHOTO
  ////////////////////////////////////////////////////////////////

  static Future<bool> uploadProfilePhotoBytes(
    Uint8List bytes,
    String filename,
  ) async {
    try {
      final token = await AuthService.getToken();

      final uri = Uri.parse("$baseUrl/profile/photo/");

      final request = http.MultipartRequest("POST", uri);

      request.headers["Authorization"] = "Bearer $token";

      request.files.add(
        http.MultipartFile.fromBytes(
          "profile_photo",
          bytes,
          filename: filename,
        ),
      );

      final response = await request.send();

      final body = await response.stream.bytesToString();

      print("PHOTO UPLOAD STATUS: ${response.statusCode}");
      print(body);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("PHOTO UPLOAD ERROR: $e");
      return false;
    }
  }

  ////////////////////////////////////////////////////////////////
  // FETCH CADET PROFILE (OFFICER VIEW)
  ////////////////////////////////////////////////////////////////

  static Future<OfficerCadetModel?> fetchCadetProfile(int cadetId) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        print("Token missing");
        return null;
      }

      final response = await http.get(
        Uri.parse("$baseUrl/officer/cadet/$cadetId/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("CADET PROFILE STATUS: ${response.statusCode}");
      print("CADET PROFILE BODY: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        return OfficerCadetModel.fromJson(decoded);
      }

      return null;
    } catch (e) {
      print("CADET PROFILE ERROR: $e");

      return null;
    }
  }
}
