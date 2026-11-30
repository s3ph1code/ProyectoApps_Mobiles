import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/get_unread_count.dart';
import '../../domain/usecases/mark_all_notifications_read.dart';
import '../../domain/usecases/mark_notification_read.dart';
import 'notifications_event.dart';
import 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotifications getNotifications;
  final GetUnreadCount getUnreadCount;
  final MarkNotificationRead markNotificationRead;
  final MarkAllNotificationsRead markAllNotificationsRead;

  NotificationsBloc({
    required this.getNotifications,
    required this.getUnreadCount,
    required this.markNotificationRead,
    required this.markAllNotificationsRead,
  }) : super(const NotificationsState()) {
    on<NotificationsRequested>(_onRequested);
    on<NotificationsRefreshed>(_onRefreshed);
    on<NotificationsUnreadCountRequested>(_onUnreadCountRequested);
    on<NotificationMarkedRead>(_onMarkedRead);
    on<NotificationsAllMarkedRead>(_onAllMarkedRead);
    on<NotificationsActionErrorDismissed>(
      (_, emit) => emit(state.copyWith(clearActionError: true)),
    );
  }

  Future<void> _onRequested(
    NotificationsRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: NotificationsStatus.loading,
        clearError: true,
        clearActionError: true,
      ),
    );

    final result = await getNotifications(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(
          status: NotificationsStatus.loaded,
          items: items,
          unreadCount: _countUnread(items),
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onRefreshed(
    NotificationsRefreshed event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.status != NotificationsStatus.loaded) {
      return _onRequested(const NotificationsRequested(), emit);
    }

    emit(state.copyWith(isReloading: true, clearActionError: true));

    final result = await getNotifications(const NoParams());
    result.fold(
      (failure) =>
          emit(state.copyWith(isReloading: false, actionError: failure.message)),
      (items) => emit(
        state.copyWith(
          status: NotificationsStatus.loaded,
          items: items,
          unreadCount: _countUnread(items),
          isReloading: false,
        ),
      ),
    );
  }

  Future<void> _onUnreadCountRequested(
    NotificationsUnreadCountRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final result = await getUnreadCount(const NoParams());
    result.fold((_) {}, (count) => emit(state.copyWith(unreadCount: count)));
  }

  Future<void> _onMarkedRead(
    NotificationMarkedRead event,
    Emitter<NotificationsState> emit,
  ) async {
    final index = state.items.indexWhere((n) => n.id == event.notificationId);
    if (index == -1 || state.items[index].isRead) return;

    final previousItems = state.items;
    final previousUnread = state.unreadCount;
    final now = DateTime.now().toUtc();
    final updated = [
      for (final item in state.items)
        if (item.id == event.notificationId)
          item.copyWith(isRead: true, readAt: now)
        else
          item,
    ];

    emit(
      state.copyWith(
        items: updated,
        unreadCount: _countUnread(updated),
        clearActionError: true,
      ),
    );

    final result = await markNotificationRead(
      MarkNotificationReadParams(event.notificationId),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          items: previousItems,
          unreadCount: previousUnread,
          actionError: failure.message,
        ),
      ),
      (_) {},
    );
  }

  Future<void> _onAllMarkedRead(
    NotificationsAllMarkedRead event,
    Emitter<NotificationsState> emit,
  ) async {
    if (!state.hasUnread || state.isMarkingAll) return;

    final previousItems = state.items;
    final previousUnread = state.unreadCount;
    final now = DateTime.now().toUtc();
    final updated = [
      for (final item in state.items)
        item.isRead ? item : item.copyWith(isRead: true, readAt: now),
    ];

    emit(
      state.copyWith(
        items: updated,
        unreadCount: 0,
        isMarkingAll: true,
        clearActionError: true,
      ),
    );

    final result = await markAllNotificationsRead(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          items: previousItems,
          unreadCount: previousUnread,
          isMarkingAll: false,
          actionError: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(isMarkingAll: false)),
    );
  }

  static int _countUnread(List<AppNotification> items) =>
      items.where((item) => !item.isRead).length;
}
