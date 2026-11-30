import 'package:bloc_test/bloc_test.dart';
import 'package:doulapp/core/router/app_router.dart';
import 'package:doulapp/core/theme/app_theme.dart';
import 'package:doulapp/features/notifications/domain/entities/app_notification.dart';
import 'package:doulapp/features/notifications/domain/entities/notification_type.dart';
import 'package:doulapp/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:doulapp/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:doulapp/features/notifications/presentation/bloc/notifications_state.dart';
import 'package:doulapp/features/notifications/presentation/pages/notifications_page.dart';
import 'package:doulapp/features/notifications/presentation/widgets/notification_bell_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationsBloc
    extends MockBloc<NotificationsEvent, NotificationsState>
    implements NotificationsBloc {}

void main() {
  late MockNotificationsBloc bloc;

  final unreadComment = AppNotification(
    id: 'n1',
    recipientId: 'u1',
    type: NotificationType.comment,
    postId: 'post-42',
    commentId: 'c1',
    title: 'Ana comentó tu publicación',
    body: 'Me sentí igual la primera semana.',
    isRead: false,
    createdAt: DateTime.utc(2026, 11, 20, 15),
  );
  final readReaction = AppNotification(
    id: 'n2',
    recipientId: 'u1',
    type: NotificationType.reaction,
    postId: 'post-10',
    title: 'Bea reaccionó a tu publicación',
    body: 'Te envió apoyo en tu publicación.',
    isRead: true,
    createdAt: DateTime.utc(2026, 11, 19, 10),
    readAt: DateTime.utc(2026, 11, 19, 11),
  );

  void usePhone(WidgetTester t) {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  setUpAll(() {
    registerFallbackValue(const NotificationsRequested());
    registerFallbackValue(const NotificationMarkedRead('n1'));
    registerFallbackValue(const NotificationsAllMarkedRead());
  });

  setUp(() {
    bloc = MockNotificationsBloc();
  });

  Widget buildRouterPage() {
    final router = GoRouter(
      initialLocation: AppRoutes.notificationsInbox,
      routes: [
        GoRoute(
          path: AppRoutes.notificationsInbox,
          builder: (_, _) => BlocProvider<NotificationsBloc>.value(
            value: bloc,
            child: const NotificationsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.postDetail,
          builder: (_, state) => Scaffold(
            body: Text('Detalle ${state.pathParameters['id']}'),
          ),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (_, _) => const Scaffold(body: Text('Preferencias avisos')),
        ),
      ],
    );
    return MaterialApp.router(theme: AppTheme.light, routerConfig: router);
  }

  group('NotificationsPage', () {
    testWidgets('muestra carga mientras llegan los avisos', (t) async {
      usePhone(t);
      when(
        () => bloc.state,
      ).thenReturn(const NotificationsState(status: NotificationsStatus.loading));

      await t.pumpWidget(buildRouterPage());

      expect(find.byKey(const Key('notifications_loading')), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('con la lista vacía muestra un mensaje amable en 390×844', (
      t,
    ) async {
      usePhone(t);
      when(() => bloc.state).thenReturn(
        const NotificationsState(status: NotificationsStatus.loaded),
      );

      await t.pumpWidget(buildRouterPage());

      expect(find.byKey(const Key('notifications_empty')), findsOneWidget);
      expect(find.text('Todavía no tienes avisos'), findsOneWidget);
      expect(
        find.byKey(const Key('notifications_mark_all_button')),
        findsNothing,
      );
      expect(t.takeException(), isNull);
    });

    testWidgets(
      'muestra título, texto, destaca no leídos y al tocar marca leído y abre la publicación',
      (t) async {
        usePhone(t);
        when(() => bloc.state).thenReturn(
          NotificationsState(
            status: NotificationsStatus.loaded,
            items: [unreadComment, readReaction],
            unreadCount: 1,
          ),
        );

        await t.pumpWidget(buildRouterPage());

        expect(find.text('Ana comentó tu publicación'), findsOneWidget);
        expect(find.text('Me sentí igual la primera semana.'), findsOneWidget);
        expect(find.byKey(const Key('notification_unread_dot_n1')), findsOneWidget);
        expect(find.byKey(const Key('notification_unread_dot_n2')), findsNothing);
        expect(find.text('Marcar todas'), findsOneWidget);
        expect(t.takeException(), isNull);

        await t.tap(find.byKey(const Key('notification_item_n1')));
        await t.pumpAndSettle();

        verify(() => bloc.add(const NotificationMarkedRead('n1'))).called(1);
        expect(find.text('Detalle post-42'), findsOneWidget);
      },
    );

    testWidgets('tocar «Marcar todas» despacha NotificationsAllMarkedRead', (
      t,
    ) async {
      usePhone(t);
      when(() => bloc.state).thenReturn(
        NotificationsState(
          status: NotificationsStatus.loaded,
          items: [unreadComment],
          unreadCount: 1,
        ),
      );

      await t.pumpWidget(buildRouterPage());
      await t.tap(find.byKey(const Key('notifications_mark_all_button')));

      verify(() => bloc.add(const NotificationsAllMarkedRead())).called(1);
    });

    testWidgets('ante un error ofrece Reintentar', (t) async {
      usePhone(t);
      when(() => bloc.state).thenReturn(
        const NotificationsState(
          status: NotificationsStatus.failure,
          errorMessage: 'Sin conexión.',
        ),
      );

      await t.pumpWidget(buildRouterPage());

      expect(find.text('No pudimos cargar tus avisos'), findsOneWidget);
      await t.tap(find.byKey(const Key('notifications_retry_button')));
      verify(() => bloc.add(const NotificationsRequested())).called(1);
    });
  });

  group('NotificationBellButton', () {
    testWidgets('muestra el contador cuando hay no leídas y 99+ si pasa de 99', (
      t,
    ) async {
      usePhone(t);
      when(() => bloc.state).thenReturn(const NotificationsState(unreadCount: 4));

      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider<NotificationsBloc>.value(
            value: bloc,
            child: Scaffold(
              body: Column(
                children: [
                  NotificationBellButton.circular(onTap: () {}),
                  NotificationBellButton.appBar(unreadCount: 120, onTap: () {}),
                  NotificationBellButton.appBar(unreadCount: 0, onTap: () {}),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('4'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      expect(find.byKey(const Key('notifications_unread_badge')), findsNWidgets(2));
      expect(t.takeException(), isNull);
    });
  });
}
