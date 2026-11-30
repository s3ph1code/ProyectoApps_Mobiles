import 'package:equatable/equatable.dart';

import 'notification_type.dart';

/// Un aviso dentro de la aplicación dirigido a la usuaria de la sesión.
class AppNotification extends Equatable {
  final String id;
  final String recipientId;
  final String? actorId;
  final NotificationType type;
  final String? postId;
  final String? commentId;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  const AppNotification({
    required this.id,
    required this.recipientId,
    this.actorId,
    required this.type,
    this.postId,
    this.commentId,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    this.readAt,
  });

  bool get hasDestination => postId != null && postId!.isNotEmpty;

  AppNotification copyWith({bool? isRead, DateTime? readAt}) => AppNotification(
    id: id,
    recipientId: recipientId,
    actorId: actorId,
    type: type,
    postId: postId,
    commentId: commentId,
    title: title,
    body: body,
    isRead: isRead ?? this.isRead,
    createdAt: createdAt,
    readAt: readAt ?? this.readAt,
  );

  @override
  List<Object?> get props => [
    id,
    recipientId,
    actorId,
    type,
    postId,
    commentId,
    title,
    body,
    isRead,
    createdAt,
    readAt,
  ];
}
