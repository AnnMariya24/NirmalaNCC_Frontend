class FeedbackModel {
  final int id;
  final String subject;
  final String message;
  final String status;

  FeedbackModel({
    required this.id,
    required this.subject,
    required this.message,
    required this.status,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['id'],
      subject: json['subject'],
      message: json['message'],
      status: json['status'],
    );
  }
}

class Poll {
  final int id;
  final String question;
  final List<PollOption> options;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isActive;

  Poll({
    required this.id,
    required this.question,
    required this.options,
    required this.createdAt,
    this.expiresAt,
    required this.isActive,
  });

  factory Poll.fromJson(Map<String, dynamic> json) {
    return Poll(
      id: json['id'] ?? 0,
      question: json['question'] ?? "No Question",
      options: (json['options'] as List? ?? [])
          .map((e) => PollOption.fromJson(e))
          .toList(),
      // Fix: Fallback to now if created_at is missing from API
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'])
          : null,
      isActive: json['is_active'] ?? true,
    );
  }
}

class PollOption {
  final int id;
  final String optionText;

  PollOption({required this.id, required this.optionText});

  factory PollOption.fromJson(Map<String, dynamic> json) {
    return PollOption(
      id: json['id'] ?? 0,
      optionText: json['option_text'] ?? "",
    );
  }
}
