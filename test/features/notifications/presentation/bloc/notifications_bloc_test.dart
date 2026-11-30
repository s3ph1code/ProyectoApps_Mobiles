import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/notifications/domain/entities/app_notification.dart';
import 'package:doulapp/features/notifications/domain/entities/notification_type.dart';
import 'package:doulapp/features/notifications/domain/usecases/get_notifications.dart';
import 'package:doulapp/features/notifications/domain/usecases/get_unread_count.dart';
import 'package:doulapp/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:doulapp/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:doulapp/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:doulapp/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:doulapp/features/notifications/presentation/bloc/notifications_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetNotifications extends Mock implements GetNotifications {}

class MockGetUnreadCount extends Mock implements GetUnreadCount {}

class MockMarkNotificationRead extends Mock implements MarkNotificationRead {}

class MockMarkAllNotificationsRead extends Mock
    implements MarkAllNotificationsRead {}

void main() {
  late MockGetNotifications getNotifications;
  late MockGetUnreadCount getUnreadCount;
  late MockMarkNotificationRead markNotificationRead;
  late MockMarkAllNotificationsRead markAllNotificationsRead;

  final unread1 = AppNotification(
    id: 'n1',
    recipientId: 'u1',
    type: NotificationType.comment,
    postId: 'p1',
    title: 'Ana comentó tu publicación',
    body: 'Qué bonito leer esto',
    isRead: false,
    createdAt: DateTime.utc(2026, 11, 20, 12),
  );
  final unread2 = AppNotification(
    id: 'n2',
    recipientId: 'u1',
    type: NotificationType.reaction,
    postId: 'p2',
    title: 'Bea reaccionó a tu publicación',
    body: 'Te envió apoyo en tu publicación.',
    isRead: false,
    createdAt: DateTime.utc(2026, 11, 20, 11),
  );
  final readItem = AppNotification(
    id: 'n3',
    recipientId: 'u1',
    type: NotificationType.reply,
    postId: 'p1',
    title: 'Carla respondió a tu comentario',
    body: 'Gracias',
    isRead: true,
    createdAt: DateTime.utc(2026, 11, 19, 10),
    readAt: DateTime.utc(2026, 11, 19, 11),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const MarkNotificationReadParams('n1'));
  });

  setUp(() {
    getNotifications = MockGetNotifications();
    getUnreadCount = MockGetUnreadCount();
    markNotificationRead = MockMarkNotificationRead();
    markAllNotificationsRead = MockMarkAllNotificationsRead();

    when(
      () => getNotifications(any()),
    ).thenAnswer((_) async => Right([unread1, unread2, readItem]));
    when(() => getUnreadCount(any())).thenAnswer((_) async => const Right(2));
    when(
      () => markNotificationRead(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => markAllNotificationsRead(any()),
    ).thenAnswer((_) async => const Right(null));
  });

  NotificationsBloc build() => NotificationsBloc(
    getNotifications: getNotifications,
    getUnreadCount: getUnreadCount,
    markNotificationRead: markNotificationRead,
    markAllNotificationsRead: markAllNotificationsRead,
  );

  blocTest<NotificationsBloc, NotificationsState>(
    'carga la lista y calcula el contador de no leídas',
    build: build,
    act: (bloc) => bloc.add(const NotificationsRequested()),
    expect: () => [
      const NotificationsState(status: NotificationsStatus.loading),
      NotificationsState(
        status: NotificationsStatus.loaded,
        items: [unread1, unread2, readItem],
        unreadCount: 2,
      ),
    ],
  );

  blocTest<NotificationsBloc, NotificationsState>(
    'si falla la carga emite failure con el mensaje',
    build: build,
    setUp: () => when(
      () => getNotifications(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure())),
    act: (bloc) => bloc.add(const NotificationsRequested()),
    expect: () => [
      const NotificationsState(status: NotificationsStatus.loading),
      NotificationsState(
        status: NotificationsStatus.failure,
        errorMessage: const NetworkFailure().message,
      ),
    ],
  );

  blocTest<NotificationsBloc, NotificationsState>(
    'actualiza el contador de no leídas de forma independiente',
    build: build,
    act: (bloc) => bloc.add(const NotificationsUnreadCountRequested()),
    expect: () => [const NotificationsState(unreadCount: 2)],
  );

  blocTest<NotificationsBloc, NotificationsState>(
    'marcar un aviso como leído reduce el contador y persiste el cambio',
    build: build,
    seed: () => NotificationsState(
      status: NotificationsStatus.loaded,
      items: [unread1, unread2],
      unreadCount: 2,
    ),
    act: (bloc) => bloc.add(const NotificationMarkedRead('n1')),
    verify: (bloc) {
      expect(bloc.state.unreadCount, 1);
      expect(bloc.state.items.first.isRead, isTrue);
      expect(bloc.state.items.last.isRead, isFalse);
      verify(
        () => markNotificationRead(const MarkNotificationReadParams('n1')),
      ).called(1);
    },
  );

  blocTest<NotificationsBloc, NotificationsState>(
    'si falla marcar un aviso como leído revierte el estado y avisa',
    build: build,
    setUp: () => when(
      () => markNotificationRead(any()),
    ).thenAnswer((_) async => const Left(ServerFailure())),
    seed: () => NotificationsState(
      status: NotificationsStatus.loaded,
      items: [unread1],
      unreadCount: 1,
    ),
    act: (bloc) => bloc.add(const NotificationMarkedRead('n1')),
    verify: (bloc) {
      expect(bloc.state.unreadCount, 1);
      expect(bloc.state.items.first.isRead, isFalse);
      expect(bloc.state.actionError, const ServerFailure().message);
    },
  );

  blocTest<NotificationsBloc, NotificationsState>(
    'marcar todos como leídos deja el contador en cero',
    build: build,
    seed: () => NotificationsState(
      status: NotificationsStatus.loaded,
      items: [unread1, unread2],
      unreadCount: 2,
    ),
    act: (bloc) => bloc.add(const NotificationsAllMarkedRead()),
    verify: (bloc) {
      expect(bloc.state.unreadCount, 0);
      expect(bloc.state.items.every((n) => n.isRead), isTrue);
      expect(bloc.state.isMarkingAll, isFalse);
      verify(() => markAllNotificationsRead(any())).called(1);
    },
  );
}
