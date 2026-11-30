import 'package:equatable/equatable.dart';

import '../../domain/entities/app_notification.dart';

enum NotificationsStatus { initial, loading, loaded, failure }

class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final List<AppNotification> items;
  final int unreadCount;
  final bool isReloading;
  final bool isMarkingAll;
  final String? errorMessage;
  final String? actionError;

  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.unreadCount = 0,
    this.isReloading = false,
    this.isMarkingAll = false,
    this.errorMessage,
    this.actionError,
  });

  bool get hasUnread => unreadCount > 0;
  bool get isEmpty => status == NotificationsStatus.loaded && items.isEmpty;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? items,
    int? unreadCount,
    bool? isReloading,
    bool? isMarkingAll,
    String? errorMessage,
    bool clearError = false,
    String? actionError,
    bool clearActionError = false,
  }) => NotificationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    unreadCount: unreadCount ?? this.unreadCount,
    isReloading: isReloading ?? this.isReloading,
    isMarkingAll: isMarkingAll ?? this.isMarkingAll,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    actionError: clearActionError ? null : (actionError ?? this.actionError),
  );

  @override
  List<Object?> get props => [
    status,
    items,
    unreadCount,
    isReloading,
    isMarkingAll,
    errorMessage,
    actionError,
  ];
}
