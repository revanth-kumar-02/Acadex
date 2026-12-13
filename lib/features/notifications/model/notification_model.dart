/// Per-user notification state joined with shared notification_events.
class UserNotificationModel {
  const UserNotificationModel({
    required this.id,
    required this.notificationId,
    required this.userId,
    required this.eventType,
    required this.title,
    required this.message,
    required this.referenceType,
    required this.referenceId,
    required this.isRead,
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final String notificationId;
  final String userId;
  final String eventType;
  final String title;
  final String message;
  final String referenceType;
  final String referenceId;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  UserNotificationModel copyWith({bool? isRead, DateTime? readAt}) {
    return UserNotificationModel(
      id: id,
      notificationId: notificationId,
      userId: userId,
      eventType: eventType,
      title: title,
      message: message,
      referenceType: referenceType,
      referenceId: referenceId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  factory UserNotificationModel.fromJson(Map<String, dynamic> json) {
    final event = json['notification_events'] as Map<String, dynamic>;
    return UserNotificationModel(
      id: json['id'] as String,
      notificationId: json['notification_id'] as String,
      userId: json['user_id'] as String,
      eventType: event['event_type'] as String,
      title: event['title'] as String,
      message: event['message'] as String,
      referenceType: event['reference_type'] as String,
      referenceId: event['reference_id'] as String,
      isRead: json['is_read'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String)
          : null,
    );
  }
}
