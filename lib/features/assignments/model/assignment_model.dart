/// Domain model for a class assignment.
class AssignmentModel {
  const AssignmentModel({
    required this.id,
    required this.classId,
    required this.title,
    required this.subject,
    required this.description,
    required this.assignedDate,
    required this.deadline,
    required this.createdBy,
    required this.createdAt,
    this.authorName = 'Classmate',
    this.attachmentUrl,
    this.attachmentName,
  });

  final String id;
  final String classId;
  final String title;
  final String subject;
  final String description;
  final DateTime assignedDate;
  final DateTime deadline;
  final String createdBy;
  final DateTime createdAt;
  final String authorName;
  final String? attachmentUrl;
  final String? attachmentName;

  bool get isOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(deadline.year, deadline.month, deadline.day);
    return due.isBefore(today);
  }

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(deadline.year, deadline.month, deadline.day);
    return due.difference(today).inDays;
  }

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>?;
    return AssignmentModel(
      id: json['id'] as String,
      classId: json['class_id'] as String,
      title: json['title'] as String,
      subject: json['subject'] as String,
      description: json['description'] as String,
      assignedDate: DateTime.parse(json['assigned_date'] as String),
      deadline: DateTime.parse(json['deadline'] as String),
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      authorName: (profile?['full_name'] as String?) ?? 'Classmate',
      attachmentUrl: json['attachment_url'] as String?,
      attachmentName: json['attachment_name'] as String?,
    );
  }
}
