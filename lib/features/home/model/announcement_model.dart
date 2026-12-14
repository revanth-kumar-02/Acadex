/// Domain model for a class announcement.
class AnnouncementModel {
  const AnnouncementModel({
    required this.id,
    required this.classId,
    required this.announcementType,
    required this.title,
    required this.description,
    required this.createdBy,
    required this.createdAt,
    this.authorName = 'Classmate',
    this.eventDate,
    this.location,
    this.attachmentUrl,
  });

  final String id;
  final String classId;
  final String announcementType;
  final String title;
  final String description;
  final String createdBy;
  final DateTime createdAt;
  final String authorName;
  final DateTime? eventDate;
  final String? location;
  final String? attachmentUrl;

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>?;
    return AnnouncementModel(
      id: json['id'] as String,
      classId: json['class_id'] as String,
      announcementType:
          (json['announcement_type'] as String?) ?? 'General Notice',
      title: json['title'] as String,
      description: json['description'] as String,
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      authorName: (profile?['full_name'] as String?) ?? 'Classmate',
      eventDate: json['event_date'] != null
          ? DateTime.parse(json['event_date'] as String)
          : null,
      location: json['location'] as String?,
      attachmentUrl: json['attachment_url'] as String?,
    );
  }
}
