class DashboardModel {
  final String name;
  final String email;
  final String cadetNumber;
  final String wing;
  final String division;
  final String bloodGroup;
  final String? profilePhoto;

  final String course;
  final String department;
  final int semester;
  final int yearOfJoining;

  final bool previouslyInNcc;
  final String? previousInstitution;
  final String? previousCertificate;

  final bool profileCompleted;

  // --- ADDED STATS FIELDS ---
  final int notificationCount;
  final String attendancePercentage;
  final int campCount;

  DashboardModel({
    required this.name,
    required this.email,
    required this.cadetNumber,
    required this.wing,
    required this.division,
    required this.bloodGroup,
    this.profilePhoto,
    required this.course,
    required this.department,
    required this.semester,
    required this.yearOfJoining,
    required this.previouslyInNcc,
    this.previousInstitution,
    this.previousCertificate,
    required this.profileCompleted,
    required this.notificationCount,
    required this.attendancePercentage,
    required this.campCount,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      // Identity mapping
      name: json["identity"]["name"] ?? "",
      email: json["identity"]["email"] ?? "",
      cadetNumber: json["identity"]["cadet_number"] ?? "",
      wing: json["identity"]["wing"] ?? "",
      division: json["identity"]["division"] ?? "",
      bloodGroup: json["identity"]["blood_group"] ?? "",
      profilePhoto: json["identity"]["profile_photo"],

      // Academic mapping
      course: json["academic_summary"]["course"] ?? "",
      department: json["academic_summary"]["department"] ?? "",
      semester: json["academic_summary"]["semester"] ?? 0,
      yearOfJoining: json["academic_summary"]["year_of_joining"] ?? 0,

      // NCC Status mapping
      previouslyInNcc: json["ncc_status"]["previously_in_ncc"] ?? false,
      previousInstitution: json["ncc_status"]["previous_ncc_institution"],
      previousCertificate: json["ncc_status"]["previous_ncc_certificate"],

      // Profile Status mapping
      profileCompleted: json["profile_status"]["profile_completed"] ?? false,

      // --- MAPPING NEW STATS ---
      // These usually come in a 'stats' block or root level from Django
      notificationCount: json["stats"]["notification_count"] ?? 0,
      attendancePercentage:
          (json["stats"]["attendance_percentage"] ?? "0").toString(),
      campCount: json["stats"]["camp_count"] ?? 0,
    );
  }
}
