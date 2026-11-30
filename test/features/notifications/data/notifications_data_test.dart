import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/exceptions.dart' as app;
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:doulapp/features/notifications/data/models/app_notification_model.dart';
import 'package:doulapp/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:doulapp/features/notifications/domain/entities/notification_type.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class MockNotificationsDataSource extends Mock
    implements NotificationsRemoteDataSource {}

void main() {
  final sampleRow = {
    'id': 'n1',
    'recipient_id': 'user-1',
    'actor_id': 'user-2',
    'notification_type': 'reply',
    'post_id': 'post-1',
    'comment_id': 'comment-2',
    'title': 'Bea respondió a tu comentario',
    'body': 'A mí también me pasó igual',
    'is_read': false,
    'created_at': '2026-11-20T18:00:00+00:00',
    'read_at': null,
  };

  group('AppNotificationModel', () {
    test('parsea todos los campos y el tipo de aviso', () {
      final model = AppNotificationModel.fromJson(sampleRow);

      expect(model.id, 'n1');
      expect(model.recipientId, 'user-1');
      expect(model.type, NotificationType.reply);
      expect(model.postId, 'post-1');
      expect(model.commentId, 'comment-2');
      expect(model.isRead, isFalse);
      expect(model.hasDestination, isTrue);
    });

    test('un tipo desconocido cae en system', () {
      final model = AppNotificationModel.fromJson({
        ...sampleRow,
        'notification_type': 'desconocido',
      });

      expect(model.type, NotificationType.system);
    });
  });

  group('NotificationsRemoteDataSourceImpl', () {
    late http.Request? lastRequest;
    late NotificationsRemoteDataSourceImpl dataSource;

    void useResponse(Object body, {int status = 200}) {
      final client = supabase.SupabaseClient(
        'http://localhost:54321',
        'public-key',
        httpClient: MockClient((request) async {
          lastRequest = request;
          return http.Response(
            jsonEncode(body),
            status,
            request: request,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      dataSource = NotificationsRemoteDataSourceImpl(client: client);
    }

    Future<void> signIn({String userId = 'user-1'}) {
      return dataSource.client.auth.recoverSession(
        jsonEncode({
          'access_token': 'token-de-prueba',
          'token_type': 'bearer',
          'refresh_token': 'refresh-de-prueba',
          'user': {'id': userId},
        }),
      );
    }

    setUp(() => lastRequest = null);

    test('fetchNotifications pide los avisos de la usuaria ordenados del más reciente', () async {
      useResponse([sampleRow]);
      await signIn();

      final items = await dataSource.fetchNotifications();

      expect(lastRequest!.method, 'GET');
      expect(lastRequest!.url.path, '/rest/v1/notifications');
      expect(lastRequest!.url.queryParameters['recipient_id'], 'eq.user-1');
      expect(
        lastRequest!.url.queryParameters['order'],
        startsWith('created_at.desc'),
      );
      expect(items, hasLength(1));
      expect(items.single.id, 'n1');
    });

    test('fetchUnreadCount consulta solo is_read=false y cuenta las filas', () async {
      useResponse([
        {'id': 'n1'},
        {'id': 'n2'},
      ]);
      await signIn();

      final count = await dataSource.fetchUnreadCount();

      expect(lastRequest!.method, 'GET');
      expect(lastRequest!.url.queryParameters['recipient_id'], 'eq.user-1');
      expect(lastRequest!.url.queryParameters['is_read'], 'eq.false');
      expect(count, 2);
    });

    test('markAsRead actualiza is_read y read_at para la usuaria', () async {
      useResponse([]);
      await signIn();

      await dataSource.markAsRead('n1');

      expect(lastRequest!.method, 'PATCH');
      expect(lastRequest!.url.path, '/rest/v1/notifications');
      expect(lastRequest!.url.queryParameters['id'], 'eq.n1');
      expect(lastRequest!.url.queryParameters['recipient_id'], 'eq.user-1');
      final body = jsonDecode(lastRequest!.body) as Map<String, dynamic>;
      expect(body['is_read'], isTrue);
      expect(DateTime.tryParse(body['read_at'] as String), isNotNull);
    });

    test('markAllAsRead marca todas las no leídas de la usuaria', () async {
      useResponse([]);
      await signIn();

      await dataSource.markAllAsRead();

      expect(lastRequest!.method, 'PATCH');
      expect(lastRequest!.url.queryParameters['recipient_id'], 'eq.user-1');
      expect(lastRequest!.url.queryParameters['is_read'], 'eq.false');
      final body = jsonDecode(lastRequest!.body) as Map<String, dynamic>;
      expect(body['is_read'], isTrue);
    });

    test('sin sesión lanza UnauthenticatedException', () async {
      useResponse([]);

      expect(
        () => dataSource.fetchNotifications(),
        throwsA(isA<app.UnauthenticatedException>()),
      );
    });

    test('un error de Postgrest lanza ServerException', () async {
      useResponse({'code': '500', 'message': 'error'}, status: 500);
      await signIn();

      expect(
        () => dataSource.fetchUnreadCount(),
        throwsA(isA<app.ServerException>()),
      );
    });
  });

  group('NotificationsRepositoryImpl', () {
    late MockNotificationsDataSource dataSource;
    late NotificationsRepositoryImpl repository;

    setUp(() {
      dataSource = MockNotificationsDataSource();
      repository = NotificationsRepositoryImpl(remoteDataSource: dataSource);
    });

    test('mapea errores de red, servidor, sesión e inesperados', () async {
      when(
        () => dataSource.fetchUnreadCount(),
      ).thenThrow(const app.NetworkException('sin red'));
      expect(
        await repository.getUnreadCount(),
        const Left<Failure, int>(NetworkFailure()),
      );

      when(
        () => dataSource.fetchUnreadCount(),
      ).thenThrow(const app.ServerException('error'));
      expect(
        await repository.getUnreadCount(),
        const Left<Failure, int>(ServerFailure()),
      );

      when(
        () => dataSource.fetchUnreadCount(),
      ).thenThrow(const app.UnauthenticatedException());
      expect(
        await repository.getUnreadCount(),
        const Left<Failure, int>(UnauthenticatedFailure()),
      );

      when(() => dataSource.fetchUnreadCount()).thenThrow(StateError('x'));
      expect(
        await repository.getUnreadCount(),
        const Left<Failure, int>(UnexpectedFailure()),
      );
    });
  });
}
