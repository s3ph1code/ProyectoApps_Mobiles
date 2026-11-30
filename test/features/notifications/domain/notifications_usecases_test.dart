import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/notifications/domain/entities/app_notification.dart';
import 'package:doulapp/features/notifications/domain/entities/notification_type.dart';
import 'package:doulapp/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:doulapp/features/notifications/domain/usecases/get_notifications.dart';
import 'package:doulapp/features/notifications/domain/usecases/get_unread_count.dart';
import 'package:doulapp/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:doulapp/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationsRepository extends Mock
    implements NotificationsRepository {}

void main() {
  late MockNotificationsRepository repository;

  final notification = AppNotification(
    id: 'n1',
    recipientId: 'u1',
    actorId: 'u2',
    type: NotificationType.comment,
    postId: 'p1',
    commentId: 'c1',
    title: 'Ana comentó tu publicación',
    body: 'Te mando un abrazo',
    isRead: false,
    createdAt: DateTime.utc(2026, 11, 20, 14),
  );

  setUp(() {
    repository = MockNotificationsRepository();
  });

  test('GetNotifications delega en el repositorio', () async {
    when(
      () => repository.getNotifications(),
    ).thenAnswer((_) async => Right([notification]));

    final result = await GetNotifications(repository)(const NoParams());

    expect(result.getOrElse(() => []), [notification]);
    verify(() => repository.getNotifications()).called(1);
  });

  test('GetUnreadCount devuelve el contador de no leídas', () async {
    when(
      () => repository.getUnreadCount(),
    ).thenAnswer((_) async => const Right(3));

    final result = await GetUnreadCount(repository)(const NoParams());

    expect(result, const Right<Failure, int>(3));
    verify(() => repository.getUnreadCount()).called(1);
  });

  test('MarkNotificationRead marca el aviso por su id', () async {
    when(
      () => repository.markNotificationRead('n1'),
    ).thenAnswer((_) async => const Right(null));

    final result = await MarkNotificationRead(repository)(
      const MarkNotificationReadParams('n1'),
    );

    expect(result.isRight(), isTrue);
    verify(() => repository.markNotificationRead('n1')).called(1);
  });

  test('MarkAllNotificationsRead marca todos los avisos como leídos', () async {
    when(
      () => repository.markAllNotificationsRead(),
    ).thenAnswer((_) async => const Right(null));

    final result = await MarkAllNotificationsRead(repository)(const NoParams());

    expect(result.isRight(), isTrue);
    verify(() => repository.markAllNotificationsRead()).called(1);
  });
}
