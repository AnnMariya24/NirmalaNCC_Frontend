class StudyMaterial {
  final int id;
  final String title;
  final String category;
  final String? fileUrl; // The absolute URL from Django
  final DateTime uploadedAt;

  StudyMaterial({
    required this.id,
    required this.title,
    required this.category,
    this.fileUrl,
    required this.uploadedAt,
  });

  factory StudyMaterial.fromJson(Map<String, dynamic> json) {
    return StudyMaterial(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      fileUrl: json['file_url'],
      uploadedAt: DateTime.parse(json['uploaded_at']),
    );
  }
}