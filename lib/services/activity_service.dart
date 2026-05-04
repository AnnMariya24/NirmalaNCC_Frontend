import '../services/api_service.dart';

class ActivityService {

  static Future<List> fetchActivities() async {

    final res = await ApiService.get(
      "/officer/activity/list/",
    );

    return res["activities"] ?? [];
  }

  static Future createActivity({
    required String title,
    required String type,
    required DateTime date,
    required String location,
  }) async {

    return await ApiService.post(
      "/officer/activity/create/",
      {
        "title": title,
        "activity_type": type,
        "date": date.toIso8601String().split("T")[0],
        "location": location
      },
    );
  }

  static Future updateActivity({
    required int id,
    required String title,
    required String location,
  }) async {

    return await ApiService.put(
      "/officer/activity/update/$id/",
      {
        "title": title,
        "location": location
      },
    );
  }

  static Future deleteActivity(int id) async {

    return await ApiService.delete(
      "/officer/activity/delete/$id/",
    );
  }
}