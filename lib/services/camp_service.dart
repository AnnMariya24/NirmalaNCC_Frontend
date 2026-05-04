import '../services/api_service.dart';

class CampService {
////////////////////////////////////////////////////////////
// FETCH CAMPS
////////////////////////////////////////////////////////////

  static Future<List> fetchCamps() async {
    final response = await ApiService.get(
      "/officer/camp/list/",
    );

    return response["camps"] ?? [];
  }

////////////////////////////////////////////////////////////
// CREATE CAMP
////////////////////////////////////////////////////////////

  static Future createCamp({
    required String title,
    required String type,
    required String location,
    required int seats,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return await ApiService.post(
      "/officer/camp/create/",
      {
        "title": title,
        "camp_type": type,
        "location": location,
        "total_seats": seats,
        "start_date": startDate.toIso8601String().split("T")[0],
        "end_date": endDate.toIso8601String().split("T")[0],
      },
    );
  }

////////////////////////////////////////////////////////////
// UPDATE CAMP
////////////////////////////////////////////////////////////

  static Future updateCamp({
    required int id,
    required String title,
    required String location,
    required int seats,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return await ApiService.put(
      "/officer/camp/update/$id/",
      {
        "title": title,
        "location": location,
        "total_seats": seats,
        "start_date": startDate.toIso8601String().split("T")[0],
        "end_date": endDate.toIso8601String().split("T")[0],
      },
    );
  }
////////////////////////////////////////////////////////////
// DELETE CAMP
////////////////////////////////////////////////////////////

  static Future deleteCamp(int id) async {
    return await ApiService.delete(
      "/officer/camp/delete/$id/",
    );
  }
  ////////////////////////////////////////////////////////////
// FETCH PARTICIPANTS
////////////////////////////////////////////////////////////

  static Future<List> fetchParticipants(int campId) async {
    final response = await ApiService.get(
      "/officer/camp/participants/$campId/",
    );

    return response["participants"] ?? [];
  }

////////////////////////////////////////////////////////////
// UPDATE PARTICIPATION STATUS
////////////////////////////////////////////////////////////

  static Future updateParticipationStatus(
    int participationId,
    String status,
  ) async {
    return await ApiService.put(
      "/officer/camp/participation/update/$participationId/",
      {
        "status": status,
      },
    );
  }

  ////////////////////////////////////////////////////////////
// SHOW INTEREST (CADET)
////////////////////////////////////////////////////////////

  static Future showInterest(int campId) async {
    return await ApiService.post(
      "/cadet/camp/interest/",
      {
        "camp_id": campId,
        // The API usually gets the Cadet ID from the Auth Token
      },
    );
  }

  static Future<List> fetchCadetCamps() async {
    final response = await ApiService.get(
      "/cadet/camp/list/",
    );

    return response["camps"] ?? [];
  }
}
