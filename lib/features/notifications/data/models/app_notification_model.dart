import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_type.dart';

class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.id,
    required super.recipientId,
    super.actorId,
    required super.type,
    super.postId,
    super.commentId,
    required super.title,
    required super.body,
    required super.isRead,
    required super.createdAt,
    super.readAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    final readAt = json['read_at'] as String?;

    return AppNotificationModel(
      id: json['id'] as String,
      recipientId: json['recipient_id'] as String,
      actorId: json['actor_id'] as String?,
      type: NotificationType.fromCode(json['notification_type'] as String),
      postId: json['post_id'] as String?,
      commentId: json['comment_id'] as String?,
      title: json['title'] as String,
      body: json['body'] as String,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: readAt == null ? null : DateTime.parse(readAt),
    );
  }
}
