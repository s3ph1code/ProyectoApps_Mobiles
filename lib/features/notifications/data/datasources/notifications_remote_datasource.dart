import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/error/exceptions.dart';
import '../models/app_notification_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<List<AppNotificationModel>> fetchNotifications();

  Future<int> fetchUnreadCount();

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead();
}

class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  final supabase.SupabaseClient client;

  NotificationsRemoteDataSourceImpl({required this.client});

  static const _columns =
      'id, recipient_id, actor_id, notification_type, post_id, comment_id, '
      'title, body, is_read, created_at, read_at';

  @override
  Future<List<AppNotificationModel>> fetchNotifications() {
    return _guard(() async {
      final userId = _requireUserId();

      final rows = await client
          .from('notifications')
          .select(_columns)
          .eq('recipient_id', userId)
          .order('created_at', ascending: false);

      return rows.map(AppNotificationModel.fromJson).toList();
    });
  }

  @override
  Future<int> fetchUnreadCount() {
    return _guard(() async {
      final userId = _requireUserId();

      final rows = await client
          .from('notifications')
          .select('id')
          .eq('recipient_id', userId)
          .eq('is_read', false);

      return rows.length;
    });
  }

  @override
  Future<void> markAsRead(String notificationId) {
    return _guard(() async {
      final userId = _requireUserId();

      await client
          .from('notifications')
          .update({
            'is_read': true,
            'read_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', notificationId)
          .eq('recipient_id', userId);
    });
  }

  @override
  Future<void> markAllAsRead() {
    return _guard(() async {
      final userId = _requireUserId();

      await client
          .from('notifications')
          .update({
            'is_read': true,
            'read_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('recipient_id', userId)
          .eq('is_read', false);
    });
  }

  String _requireUserId() {
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw const UnauthenticatedException();
    return userId;
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on supabase.AuthException catch (e) {
      throw AuthException(e.message, code: e.code ?? e.statusCode);
    } on supabase.PostgrestException catch (e) {
      throw ServerException(e.message);
    } on SocketException catch (e) {
      throw NetworkException(e.message);
    } on TimeoutException {
      throw const NetworkException('Tiempo de espera agotado.');
    } on FormatException catch (e) {
      throw ServerException(e.message);
    }
  }
}
