class AttendanceHistory {
  final String activityName;
  final String date;
  final String status;

  AttendanceHistory({
    required this.activityName,
    required this.date,
    required this.status,
  });

  // This is the "Factory" that takes the Map from your API and turns it into this Class
  factory AttendanceHistory.fromJson(Map<String, dynamic> json) {
    return AttendanceHistory(
      // We use '??' to provide fallbacks so the app doesn't crash if data is missing
      activityName: json['activity_name'] ?? json['title'] ?? 'N/A',
      date: json['date'] ?? '',
      status: json['status'] ?? 'ABSENT',
    );
  }

  // Helper to check status easily in the UI
  bool get isPresent => status.toUpperCase() == "PRESENT";
}
