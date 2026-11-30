import 'package:bloc_test/bloc_test.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/router/app_router.dart';
import 'package:doulapp/features/community/domain/entities/post_comment.dart';
import 'package:doulapp/features/community/domain/entities/reaction_type.dart';
import 'package:doulapp/features/community/domain/entities/share_channel.dart';
import 'package:doulapp/features/community/domain/entities/post_type.dart';
import 'package:doulapp/features/community/domain/entities/post_visibility.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_event.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_state.dart';
import 'package:doulapp/features/community/presentation/bloc/create_post_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/create_post_event.dart';
import 'package:doulapp/features/community/presentation/bloc/create_post_state.dart';
import 'package:doulapp/features/community/presentation/bloc/feed_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/feed_event.dart';
import 'package:doulapp/features/community/presentation/bloc/feed_state.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_event.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_state.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_event.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_state.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_event.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_state.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_event.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_state.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_event.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_state.dart';
import 'package:doulapp/features/community/presentation/pages/create_post_page.dart';
import 'package:doulapp/features/community/presentation/pages/feed_page.dart';
import 'package:doulapp/features/community/presentation/pages/post_detail_page.dart';
import 'package:doulapp/features/community/presentation/pages/saved_posts_page.dart';
import 'package:doulapp/features/community/presentation/pages/topics_page.dart';
import 'package:doulapp/features/community/presentation/utils/community_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../fixtures.dart';

class MockFeedBloc extends MockBloc<FeedEvent, FeedState> implements FeedBloc {}

class MockPostDetailBloc extends MockBloc<PostDetailEvent, PostDetailState>
    implements PostDetailBloc {}

class MockCreatePostBloc extends MockBloc<CreatePostEvent, CreatePostState>
    implements CreatePostBloc {}

class MockCommentsBloc extends MockBloc<CommentsEvent, CommentsState>
    implements CommentsBloc {}

class MockReactionBloc extends MockBloc<ReactionEvent, ReactionState>
    implements ReactionBloc {}

class MockSavedPostsBloc extends MockBloc<SavedPostsEvent, SavedPostsState>
    implements SavedPostsBloc {}

class MockTopicsBloc extends MockBloc<TopicsEvent, TopicsState>
    implements TopicsBloc {}

class MockSharePostBloc extends MockBloc<SharePostEvent, SharePostState>
    implements SharePostBloc {}

void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() {
    registerFallbackValue(const FeedRequested());
    registerFallbackValue(const PostDetailRequested(''));
    registerFallbackValue(const CreatePostStarted());
    registerFallbackValue(const CommentsRequested(''));
    registerFallbackValue(const ReactionNoticeDismissed());
    registerFallbackValue(const SavedPostsRequested());
    registerFallbackValue(const SavedPostsNoticeDismissed());
    registerFallbackValue(const TopicsRequested());
    registerFallbackValue(const SharePostNoticeDismissed());
    registerFallbackValue(const TopicFollowToggled(''));
    registerFallbackValue(const FeedMyTopicsSelected([]));
  });

  group('FeedPage', () {
    late MockFeedBloc bloc;
    late MockReactionBloc reactionBloc;
    late MockSavedPostsBloc savedBloc;
    late MockTopicsBloc topicsBloc;
    late MockSharePostBloc shareBloc;

    setUp(() {
      bloc = MockFeedBloc();
      reactionBloc = MockReactionBloc();
      savedBloc = MockSavedPostsBloc();
      topicsBloc = MockTopicsBloc();
      shareBloc = MockSharePostBloc();
      when(() => topicsBloc.state).thenReturn(
        const TopicsLoaded(categories: testCategories, followedIds: {'cat-1'}),
      );
      when(() => shareBloc.state).thenReturn(const SharePostState());
      when(() => reactionBloc.state).thenReturn(const ReactionState());
      when(
        () => savedBloc.state,
      ).thenReturn(const SavedPostsLoaded(posts: [], savedIds: {}));
    });

    /// [composerResult] es lo que devuelve la pantalla «Escribir» al cerrarse.
    Widget build({bool? composerResult}) {
      final router = GoRouter(
        initialLocation: AppRoutes.community,
        routes: [
          GoRoute(
            path: AppRoutes.community,
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider<FeedBloc>.value(value: bloc),
                BlocProvider<ReactionBloc>.value(value: reactionBloc),
                BlocProvider<SavedPostsBloc>.value(value: savedBloc),
                BlocProvider<TopicsBloc>.value(value: topicsBloc),
                BlocProvider<SharePostBloc>.value(value: shareBloc),
              ],
              child: const FeedPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.createPost,
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () => context.pop(composerResult),
                child: const Text('Cerrar escribir'),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.postDetail,
            builder: (_, state) =>
                Scaffold(body: Text('Detalle ${state.pathParameters['id']}')),
          ),
          GoRoute(
            path: AppRoutes.savedPosts,
            builder: (_, _) =>
                const Scaffold(body: Text('Pantalla de guardadas')),
          ),
          GoRoute(
            path: AppRoutes.topics,
            builder: (_, _) => const Scaffold(body: Text('Pantalla de temas')),
          ),
        ],
      );
      return MaterialApp.router(routerConfig: router);
    }

    FeedLoaded loaded({String? category, bool hasMore = false}) => FeedLoaded(
      categories: testCategories,
      posts: [
        makePost('p1', authorName: 'Ana', categories: const [emotions]),
        makePost('p2', authorName: null, type: PostType.experience),
      ],
      selectedCategoryId: category,
      hasMore: hasMore,
    );

    testWidgets('muestra autora, tipo, extracto, categorías y contadores', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());

      await tester.pumpWidget(build());

      expect(find.text('Comunidad'), findsOneWidget);
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text(anonymousAuthorName), findsOneWidget);
      expect(find.text('Pregunta'), findsOneWidget);
      expect(find.text('Experiencia'), findsOneWidget);
      expect(
        find.text('De noche todo se siente más pesado.'),
        findsNWidgets(2),
      );
      expect(find.byKey(const Key('post_reactions_p1')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('post_comments_p1')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('los chips filtran por categoría y «Todas» quita el filtro', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded(category: 'cat-1'));

      await tester.pumpWidget(build());
      await tester.ensureVisible(find.byKey(const Key('feed_filter_cat-2')));
      await tester.tap(find.byKey(const Key('feed_filter_cat-2')));
      await tester.ensureVisible(find.byKey(const Key('feed_filter_all')));
      await tester.tap(find.byKey(const Key('feed_filter_all')));

      verify(() => bloc.add(const FeedCategorySelected('cat-2'))).called(1);
      verify(() => bloc.add(const FeedCategorySelected(null))).called(1);
    });

    testWidgets('tocar una publicación abre su detalle', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('feed_post_p1')));
      await tester.pumpAndSettle();

      expect(find.text('Detalle p1'), findsOneWidget);
    });

    testWidgets('al bajar hasta el final pide la página siguiente', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        FeedLoaded(
          categories: testCategories,
          posts: makePosts(20),
          hasMore: true,
        ),
      );

      await tester.pumpWidget(build());
      // Las tarjetas Liquid Glass son más altas: se arrastra lo bastante
      // para llegar al final de 20 publicaciones.
      await tester.drag(
        find.byKey(const Key('feed_list')),
        const Offset(0, -20000),
      );
      await tester.pump();

      verify(
        () => bloc.add(const FeedNextPageRequested()),
      ).called(greaterThan(0));
    });

    testWidgets(
      'si falla la página siguiente deja reintentar sin perder la lista',
      (tester) async {
        usePhone(tester);
        when(() => bloc.state).thenReturn(
          loaded(hasMore: true).copyWith(loadMoreError: 'No hay conexión.'),
        );

        await tester.pumpWidget(build());

        expect(find.byKey(const Key('feed_post_p1')), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const Key('feed_load_more_retry')),
          200,
          scrollable: find.descendant(
            of: find.byKey(const Key('feed_list')),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.tap(find.byKey(const Key('feed_load_more_retry')));

        verify(
          () => bloc.add(const FeedNextPageRequested()),
        ).called(greaterThan(0));
      },
    );

    testWidgets('con la lista vacía de una categoría ofrece ver todas', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        const FeedLoaded(
          categories: testCategories,
          posts: [],
          selectedCategoryId: 'cat-1',
        ),
      );

      await tester.pumpWidget(build());

      expect(
        find.text('Aún no hay publicaciones en esta categoría'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('feed_empty_show_all')));
      verify(() => bloc.add(const FeedCategorySelected(null))).called(1);
    });

    testWidgets('ante un error muestra el mensaje y permite reintentar', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(const FeedFailure('No hay conexión.'));

      await tester.pumpWidget(build());

      expect(find.text('No hay conexión.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('feed_retry_button')));
      verify(() => bloc.add(const FeedRequested())).called(1);
    });

    testWidgets('al publicar desde «Escribir» vuelve a «Todas»', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded(category: 'cat-2'));

      await tester.pumpWidget(build(composerResult: true));
      await tester.tap(find.byKey(const Key('feed_write_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerrar escribir'));
      await tester.pumpAndSettle();

      verify(() => bloc.add(const FeedCategorySelected(null))).called(1);
    });

    testWidgets('se puede guardar una publicación desde el feed', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('post_save_p1')));

      verify(
        () => savedBloc.add(PostSaveToggled(loaded().posts.first)),
      ).called(1);
    });

    testWidgets('una publicación guardada se ve guardada', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());
      when(() => savedBloc.state).thenReturn(
        SavedPostsLoaded(posts: [makePost('p1')], savedIds: const {'p1'}),
      );

      await tester.pumpWidget(build());

      final guardada = tester.widget<IconButton>(
        find.byKey(const Key('post_save_p1')),
      );
      final sinGuardar = tester.widget<IconButton>(
        find.byKey(const Key('post_save_p2')),
      );
      expect((guardada.icon as Icon).icon, Icons.bookmark_rounded);
      expect((sinGuardar.icon as Icon).icon, Icons.bookmark_border_rounded);
    });

    testWidgets('mientras las guardadas cargan el botón no responde', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());
      when(() => savedBloc.state).thenReturn(const SavedPostsLoading());

      await tester.pumpWidget(build());

      final boton = tester.widget<IconButton>(
        find.byKey(const Key('post_save_p1')),
      );
      expect(boton.onPressed, isNull);
    });

    testWidgets('desde Comunidad se llega a «Guardadas»', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('feed_saved_button')));
      await tester.pumpAndSettle();

      expect(find.text('Pantalla de guardadas'), findsOneWidget);
    });

    testWidgets('«Mis temas» filtra por los temas que sigue', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('feed_filter_my_topics')));

      verify(() => bloc.add(const FeedMyTopicsSelected(['cat-1']))).called(1);
    });

    testWidgets('sin temas seguidos «Mis temas» lleva a elegirlos', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());
      when(() => topicsBloc.state).thenReturn(
        const TopicsLoaded(categories: testCategories, followedIds: {}),
      );

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('feed_filter_my_topics')));
      await tester.pumpAndSettle();

      expect(find.text('Pantalla de temas'), findsOneWidget);
      verifyNever(() => bloc.add(any(that: isA<FeedMyTopicsSelected>())));
    });

    testWidgets('con «Mis temas» y sin publicaciones lo explica', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        const FeedLoaded(
          categories: testCategories,
          posts: [],
          myTopicIds: ['cat-1'],
        ),
      );

      await tester.pumpWidget(build());

      expect(find.byKey(const Key('feed_empty_my_topics')), findsOneWidget);

      await tester.tap(find.byKey(const Key('feed_empty_show_all')));

      verify(() => bloc.add(const FeedCategorySelected(null))).called(1);
    });

    testWidgets('compartir ofrece enlace y WhatsApp, y avisa del resultado', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('post_share_p1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('share_option_link')), findsOneWidget);
      expect(find.byKey(const Key('share_option_whatsapp')), findsOneWidget);

      await tester.tap(find.byKey(const Key('share_option_whatsapp')));
      await tester.pumpAndSettle();

      verify(
        () => shareBloc.add(
          const PostShareRequested(
            postId: 'p1',
            channel: ShareChannel.whatsapp,
          ),
        ),
      ).called(1);
    });

    testWidgets('si compartir falla el aviso deja reintentar', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());
      whenListen(
        shareBloc,
        Stream.fromIterable([
          const SharePostState(),
          const SharePostState(
            noticeMessage:
                'No pudimos abrir WhatsApp. Prueba copiando el enlace.',
            isError: true,
            retryPostId: 'p1',
            retryChannel: ShareChannel.whatsapp,
          ),
        ]),
        initialState: const SharePostState(),
      );

      await tester.pumpWidget(build());
      await tester.pump();

      expect(
        find.text('No pudimos abrir WhatsApp. Prueba copiando el enlace.'),
        findsOneWidget,
      );

      // El SnackBar entra con animación: sin esperarla el botón aún no está
      // donde se puede tocar.
      await tester.pump(const Duration(milliseconds: 750));
      await tester.tap(find.text('Reintentar'));

      verify(
        () => shareBloc.add(
          const PostShareRequested(
            postId: 'p1',
            channel: ShareChannel.whatsapp,
          ),
        ),
      ).called(1);
    });

    testWidgets('se puede reaccionar desde el feed', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());

      await tester.pumpWidget(build());

      // Solo queda el corazón: sin «Te apoyo» ni «Me pasa igual».
      expect(find.text('Te apoyo'), findsNothing);
      expect(find.text('Me pasa igual'), findsNothing);
      expect(find.byKey(const Key('post_reaction_thanks_p1')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('post_reaction_thanks_p1')),
          matching: find.byIcon(Icons.favorite_border_rounded),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('post_reaction_thanks_p1')));

      final post = loaded().posts.first;
      verify(
        () => reactionBloc.add(
          ReactionToggled(post: post, type: ReactionType.thanks),
        ),
      ).called(1);
    });

    testWidgets('el total muestra la reacción recién hecha, no la del feed', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());
      when(() => reactionBloc.state).thenReturn(
        const ReactionState(
          changed: {'p1': PostReaction(mine: ReactionType.same, count: 9)},
        ),
      );

      await tester.pumpWidget(build());

      final total = find.byKey(const Key('post_reactions_p1'));
      expect(total, findsOneWidget);
      expect(tester.widget<Text>(total).data, '9');
    });

    testWidgets('si la reacción no se pudo guardar avisa una sola vez', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());
      whenListen(
        reactionBloc,
        Stream.fromIterable([
          const ReactionState(),
          const ReactionState(
            noticeMessage:
                'No pudimos guardar tu reacción. Inténtalo de nuevo.',
          ),
        ]),
        initialState: const ReactionState(),
      );

      await tester.pumpWidget(build());
      await tester.pump();

      expect(
        find.text('No pudimos guardar tu reacción. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      verify(() => reactionBloc.add(const ReactionNoticeDismissed())).called(1);
    });

    testWidgets('salir de «Escribir» sin publicar no recarga', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(loaded());

      await tester.pumpWidget(build(composerResult: false));
      await tester.tap(find.byKey(const Key('feed_write_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerrar escribir'));
      await tester.pumpAndSettle();

      verifyNever(() => bloc.add(any()));
    });
  });

  group('PostDetailPage', () {
    late MockPostDetailBloc bloc;
    late MockCommentsBloc commentsBloc;
    late MockReactionBloc reactionBloc;
    late MockSavedPostsBloc savedBloc;
    late MockSharePostBloc shareBloc;

    setUp(() {
      bloc = MockPostDetailBloc();
      commentsBloc = MockCommentsBloc();
      reactionBloc = MockReactionBloc();
      savedBloc = MockSavedPostsBloc();
      shareBloc = MockSharePostBloc();
      when(() => shareBloc.state).thenReturn(const SharePostState());
      when(
        () => savedBloc.state,
      ).thenReturn(const SavedPostsLoaded(posts: [], savedIds: {}));
      when(
        () => commentsBloc.state,
      ).thenReturn(const CommentsLoaded(postId: 'p0', comments: []));
      when(() => reactionBloc.state).thenReturn(const ReactionState());
    });

    Widget build() => MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<PostDetailBloc>.value(value: bloc),
          BlocProvider<CommentsBloc>.value(value: commentsBloc),
          BlocProvider<ReactionBloc>.value(value: reactionBloc),
          BlocProvider<SavedPostsBloc>.value(value: savedBloc),
          BlocProvider<SharePostBloc>.value(value: shareBloc),
        ],
        child: const PostDetailPage(postId: 'p0'),
      ),
    );

    /// Comentarios cargados, con una respuesta bajo el primer comentario.
    CommentsLoaded conversacion({
      PostComment? replyingTo,
      bool isSending = false,
    }) => CommentsLoaded(
      postId: 'p0',
      comments: [
        makeComment('c1'),
        makeComment('r1', parent: 'c1'),
      ],
      replyingTo: replyingTo,
      isSending: isSending,
    );

    testWidgets(
      'muestra el texto completo y los comentarios con sus respuestas',
      (tester) async {
        usePhone(tester);
        final longBody = 'Una línea larga. ' * 10;
        when(
          () => bloc.state,
        ).thenReturn(PostDetailLoaded(post: makePost('p0', body: longBody)));
        when(() => commentsBloc.state).thenReturn(conversacion());

        await tester.pumpWidget(build());

        final body = tester.widget<Text>(find.text(longBody));
        expect(body.maxLines, isNull);
        expect(find.text('Comentarios (2)'), findsOneWidget);
        expect(find.text('Comentario c1'), findsOneWidget);
        expect(find.text('Comentario r1'), findsOneWidget);
        final reply = tester.widget<Padding>(
          find.byKey(const Key('comment_r1')),
        );
        expect(reply.padding, const EdgeInsets.only(left: 28));
      },
    );

    testWidgets('el contador de comentarios sigue a los que se están viendo', (
      tester,
    ) async {
      usePhone(tester);
      when(
        () => bloc.state,
      ).thenReturn(PostDetailLoaded(post: makePost('p0', comments: 99)));
      when(() => commentsBloc.state).thenReturn(conversacion());

      await tester.pumpWidget(build());

      expect(
        find.descendant(
          of: find.byKey(const Key('post_comments_p0')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('sin comentarios lo dice', (tester) async {
      usePhone(tester);
      when(
        () => bloc.state,
      ).thenReturn(PostDetailLoaded(post: makePost('p0', comments: 0)));

      await tester.pumpWidget(build());

      expect(find.byKey(const Key('post_detail_no_comments')), findsOneWidget);
    });

    testWidgets('escribir y enviar manda el comentario', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(PostDetailLoaded(post: makePost('p0')));
      when(() => commentsBloc.state).thenReturn(conversacion());

      await tester.pumpWidget(build());
      await tester.enterText(
        find.byKey(const Key('comment_field')),
        '  Te acompaño.  ',
      );
      await tester.tap(find.byKey(const Key('comment_send')));

      verify(
        () => commentsBloc.add(const CommentSubmitted('Te acompaño.')),
      ).called(1);
    });

    testWidgets('un comentario en blanco no se envía', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(PostDetailLoaded(post: makePost('p0')));
      when(() => commentsBloc.state).thenReturn(conversacion());

      await tester.pumpWidget(build());
      await tester.enterText(find.byKey(const Key('comment_field')), '   ');
      await tester.tap(find.byKey(const Key('comment_send')));

      verifyNever(() => commentsBloc.add(any(that: isA<CommentSubmitted>())));
    });

    testWidgets('«Responder» solo está en los comentarios originales', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(PostDetailLoaded(post: makePost('p0')));
      when(() => commentsBloc.state).thenReturn(conversacion());

      await tester.pumpWidget(build());

      expect(find.byKey(const Key('comment_reply_c1')), findsOneWidget);
      expect(find.byKey(const Key('comment_reply_r1')), findsNothing);

      await tester.tap(find.byKey(const Key('comment_reply_c1')));

      verify(
        () => commentsBloc.add(CommentReplyStarted(makeComment('c1'))),
      ).called(1);
    });

    testWidgets('al responder se ve a quién y se puede cancelar', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(PostDetailLoaded(post: makePost('p0')));
      when(
        () => commentsBloc.state,
      ).thenReturn(conversacion(replyingTo: makeComment('c1')));

      await tester.pumpWidget(build());

      expect(find.text('Respondiendo a Bea'), findsOneWidget);

      await tester.tap(find.byKey(const Key('comment_reply_cancel')));

      verify(() => commentsBloc.add(const CommentReplyCancelled())).called(1);
    });

    testWidgets('mientras envía no se puede enviar otra vez', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(PostDetailLoaded(post: makePost('p0')));
      when(() => commentsBloc.state).thenReturn(conversacion(isSending: true));

      await tester.pumpWidget(build());

      expect(find.byKey(const Key('comment_sending')), findsOneWidget);
      expect(find.byKey(const Key('comment_send')), findsNothing);
    });

    testWidgets('si el envío falla avisa y conserva el texto escrito', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(PostDetailLoaded(post: makePost('p0')));
      whenListen(
        commentsBloc,
        Stream.fromIterable([
          conversacion(),
          CommentsLoaded(
            postId: 'p0',
            comments: conversacion().comments,
            sendError: const NetworkFailure().message,
          ),
        ]),
        initialState: conversacion(),
      );

      await tester.pumpWidget(build());
      await tester.enterText(
        find.byKey(const Key('comment_field')),
        'Te acompaño',
      );
      await tester.pump();
      await tester.pump();

      expect(find.text(const NetworkFailure().message), findsOneWidget);
      expect(find.text('Te acompaño'), findsOneWidget);
      verify(
        () => commentsBloc.add(const CommentSendErrorDismissed()),
      ).called(1);
    });

    testWidgets('si no se pudieron cargar los comentarios deja reintentar', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(PostDetailLoaded(post: makePost('p0')));
      when(
        () => commentsBloc.state,
      ).thenReturn(const CommentsFailure('No hay conexión.'));

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('comments_retry')));

      verify(() => commentsBloc.add(const CommentsRequested('p0'))).called(1);
    });

    testWidgets('en el detalle también se puede reaccionar', (tester) async {
      usePhone(tester);
      // Una reacción antigua («Me pasa igual») se ve como corazón lleno y al
      // pulsarlo se quita esa misma reacción.
      final post = makePost('p0', myReaction: ReactionType.same);
      when(() => bloc.state).thenReturn(PostDetailLoaded(post: post));

      await tester.pumpWidget(build());
      expect(
        find.descendant(
          of: find.byKey(const Key('post_reaction_thanks_p0')),
          matching: find.byIcon(Icons.favorite_rounded),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('post_reaction_thanks_p0')));

      verify(
        () => reactionBloc.add(
          ReactionToggled(post: post, type: ReactionType.same),
        ),
      ).called(1);
    });

    testWidgets('ante un error permite reintentar', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        const PostDetailFailure('Esa publicación ya no está disponible.'),
      );

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('post_detail_retry')));

      verify(() => bloc.add(const PostDetailRequested('p0'))).called(1);
    });
  });

  group('CreatePostPage', () {
    late MockCreatePostBloc bloc;

    setUp(() => bloc = MockCreatePostBloc());

    const editing = CreatePostState(
      status: CreatePostStatus.editing,
      categories: testCategories,
    );

    Widget build() {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  final result = await context.push<bool>(AppRoutes.createPost);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('resultado $result')),
                    );
                  }
                },
                child: const Text('Abrir'),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.createPost,
            builder: (_, _) => BlocProvider<CreatePostBloc>.value(
              value: bloc,
              child: const CreatePostPage(),
            ),
          ),
        ],
      );
      return MaterialApp.router(routerConfig: router);
    }

    /// [settle] en falso para estados con animaciones infinitas (el
    /// indicador de envío), donde pumpAndSettle nunca termina.
    Future<void> open(WidgetTester tester, {bool settle = true}) async {
      await tester.pumpWidget(build());
      await tester.tap(find.text('Abrir'));
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    testWidgets('muestra tipo, categorías, texto y visibilidad', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(editing);

      await open(tester);

      expect(find.text('Experiencia'), findsOneWidget);
      expect(find.text('Pregunta'), findsOneWidget);
      expect(find.text('Mensaje'), findsOneWidget);
      expect(find.byKey(const Key('create_post_body')), findsOneWidget);
      expect(find.text('Publicar'), findsOneWidget);
      // Sin textos técnicos sobre el formato de las imágenes.
      expect(find.textContaining('5 MB'), findsNothing);

      await tester.tap(find.byKey(const Key('create_post_category_picker')));
      await tester.pumpAndSettle();
      expect(find.text('Emociones'), findsOneWidget);
      await tester.tap(find.byKey(const Key('create_post_category_done')));
      await tester.pumpAndSettle();

      // Quién puede verla se elige desde el ojo de la esquina superior.
      await tester.tap(find.byKey(const Key('create_post_visibility_button')));
      await tester.pumpAndSettle();
      expect(find.text(PostVisibility.community.label), findsOneWidget);
      expect(find.text(PostVisibility.public.label), findsOneWidget);
    });

    testWidgets('cada elección llega al BLoC', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(editing);

      await open(tester);
      await tester.tap(find.byKey(const Key('create_post_type_question')));
      await tester.tap(find.byKey(const Key('create_post_category_picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('create_post_category_cat-2')));
      await tester.tap(find.byKey(const Key('create_post_category_done')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('create_post_body')), 'Hola');
      await tester.tap(find.byKey(const Key('create_post_visibility_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('create_post_visibility_public')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('create_post_submit')));

      verify(
        () => bloc.add(const CreatePostTypeChanged(PostType.question)),
      ).called(1);
      verify(
        () => bloc.add(const CreatePostCategoryToggled('cat-2')),
      ).called(1);
      verify(() => bloc.add(const CreatePostBodyChanged('Hola'))).called(1);
      verify(
        () =>
            bloc.add(const CreatePostVisibilityChanged(PostVisibility.public)),
      ).called(1);
      verify(() => bloc.add(const CreatePostSubmitted())).called(1);
    });

    testWidgets('muestra el error y conserva lo escrito', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        editing.copyWith(
          body: 'Lo que escribí',
          errorMessage: 'No hay conexión.',
        ),
      );

      await open(tester);

      expect(find.byKey(const Key('create_post_error')), findsOneWidget);
      expect(find.text('Lo que escribí'), findsOneWidget);
    });

    testWidgets('mientras publica no deja volver a enviar', (tester) async {
      usePhone(tester);
      when(
        () => bloc.state,
      ).thenReturn(editing.copyWith(status: CreatePostStatus.submitting));

      await open(tester, settle: false);

      final button = tester.widget<ElevatedButton>(
        find.byKey(const Key('create_post_submit')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('al publicar se cierra devolviendo true', (tester) async {
      usePhone(tester);
      whenListen(
        bloc,
        Stream.fromIterable([
          editing.copyWith(status: CreatePostStatus.submitting),
          editing.copyWith(status: CreatePostStatus.success),
        ]),
        initialState: editing,
      );

      await open(tester);
      await tester.pumpAndSettle();

      expect(find.byType(CreatePostPage), findsNothing);
      expect(find.text('resultado true'), findsOneWidget);
    });

    testWidgets('cerrar sin publicar devuelve false', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(editing);

      await open(tester);
      await tester.tap(find.byKey(const Key('create_post_close')));
      await tester.pumpAndSettle();

      expect(find.text('resultado false'), findsOneWidget);
    });

    testWidgets('si no cargan las categorías permite reintentar', (
      tester,
    ) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        const CreatePostState(
          status: CreatePostStatus.categoriesFailure,
          errorMessage: 'No hay conexión.',
        ),
      );

      await open(tester);
      await tester.tap(find.byKey(const Key('create_post_retry')));

      verify(() => bloc.add(const CreatePostStarted())).called(1);
    });
  });

  group('SavedPostsPage', () {
    late MockSavedPostsBloc bloc;
    late MockReactionBloc reactionBloc;

    setUp(() {
      bloc = MockSavedPostsBloc();
      reactionBloc = MockReactionBloc();
      when(() => reactionBloc.state).thenReturn(const ReactionState());
    });

    Widget build() {
      final router = GoRouter(
        initialLocation: AppRoutes.savedPosts,
        routes: [
          GoRoute(
            path: AppRoutes.savedPosts,
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider<SavedPostsBloc>.value(value: bloc),
                BlocProvider<ReactionBloc>.value(value: reactionBloc),
              ],
              child: const SavedPostsPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.postDetail,
            builder: (_, state) =>
                Scaffold(body: Text('Detalle ${state.pathParameters['id']}')),
          ),
        ],
      );
      return MaterialApp.router(routerConfig: router);
    }

    testWidgets('muestra solo las guardadas y abre su detalle', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        SavedPostsLoaded(
          posts: [makePost('p1'), makePost('p2')],
          savedIds: const {'p1', 'p2'},
        ),
      );

      await tester.pumpWidget(build());

      expect(find.text('Guardadas'), findsOneWidget);
      expect(find.byKey(const Key('saved_post_p1')), findsOneWidget);
      expect(find.byKey(const Key('saved_post_p2')), findsOneWidget);

      await tester.tap(find.byKey(const Key('saved_post_p1')));
      await tester.pumpAndSettle();

      expect(find.text('Detalle p1'), findsOneWidget);
    });

    testWidgets('quitar de guardadas la saca de la lista', (tester) async {
      usePhone(tester);
      final post = makePost('p1');
      when(
        () => bloc.state,
      ).thenReturn(SavedPostsLoaded(posts: [post], savedIds: const {'p1'}));

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('post_save_p1')));

      verify(() => bloc.add(PostSaveToggled(post))).called(1);
    });

    testWidgets('con la lista vacía da un mensaje amable', (tester) async {
      usePhone(tester);
      when(
        () => bloc.state,
      ).thenReturn(const SavedPostsLoaded(posts: [], savedIds: {}));

      await tester.pumpWidget(build());

      expect(find.byKey(const Key('saved_posts_empty')), findsOneWidget);
      expect(find.text('Aún no has guardado publicaciones'), findsOneWidget);
    });

    testWidgets('ante un error permite reintentar', (tester) async {
      usePhone(tester);
      when(
        () => bloc.state,
      ).thenReturn(const SavedPostsFailure('No hay conexión.'));

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('saved_posts_retry')));

      verify(() => bloc.add(const SavedPostsRequested())).called(1);
    });

    testWidgets('si no se pudo quitar avisa y lo da por avisado', (
      tester,
    ) async {
      usePhone(tester);
      final cargada = SavedPostsLoaded(
        posts: [makePost('p1')],
        savedIds: const {'p1'},
      );
      whenListen(
        bloc,
        Stream.fromIterable([
          cargada,
          cargada.copyWith(
            noticeMessage: () =>
                'No pudimos quitarla de guardadas. Inténtalo de nuevo.',
          ),
        ]),
        initialState: cargada,
      );

      await tester.pumpWidget(build());
      await tester.pump();

      expect(
        find.text('No pudimos quitarla de guardadas. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      verify(() => bloc.add(const SavedPostsNoticeDismissed())).called(1);
    });
  });

  group('TopicsPage', () {
    late MockTopicsBloc bloc;

    setUp(() => bloc = MockTopicsBloc());

    Widget build() => MaterialApp(
      home: BlocProvider<TopicsBloc>.value(
        value: bloc,
        child: const TopicsPage(),
      ),
    );

    testWidgets('muestra los temas y cuáles sigue', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        const TopicsLoaded(categories: testCategories, followedIds: {'cat-1'}),
      );

      await tester.pumpWidget(build());

      expect(find.text('Mis temas'), findsOneWidget);
      expect(find.text('Emociones'), findsOneWidget);
      expect(find.text('Sueño y cansancio'), findsOneWidget);
      expect(find.text('Sigues 1 tema'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.add_circle_outline_rounded), findsOneWidget);
    });

    testWidgets('tocar un tema lo sigue o lo deja de seguir', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        const TopicsLoaded(categories: testCategories, followedIds: {}),
      );

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('topic_cat-2')));

      verify(() => bloc.add(const TopicFollowToggled('cat-2'))).called(1);
    });

    testWidgets('sin temas seguidos lo dice', (tester) async {
      usePhone(tester);
      when(() => bloc.state).thenReturn(
        const TopicsLoaded(categories: testCategories, followedIds: {}),
      );

      await tester.pumpWidget(build());

      expect(find.text('Aún no sigues ningún tema'), findsOneWidget);
    });

    testWidgets('ante un error permite reintentar', (tester) async {
      usePhone(tester);
      when(
        () => bloc.state,
      ).thenReturn(const TopicsFailure('No hay conexión.'));

      await tester.pumpWidget(build());
      await tester.tap(find.byKey(const Key('topics_retry')));

      verify(() => bloc.add(const TopicsRequested())).called(1);
    });

    testWidgets('si no se pudo seguir avisa y lo da por avisado', (
      tester,
    ) async {
      usePhone(tester);
      const cargado = TopicsLoaded(
        categories: testCategories,
        followedIds: {'cat-1'},
      );
      whenListen(
        bloc,
        Stream.fromIterable([
          cargado,
          cargado.copyWith(
            noticeMessage: () =>
                'No pudimos seguir el tema. Inténtalo de nuevo.',
          ),
        ]),
        initialState: cargado,
      );

      await tester.pumpWidget(build());
      await tester.pump();

      expect(
        find.text('No pudimos seguir el tema. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      verify(() => bloc.add(const TopicsNoticeDismissed())).called(1);
    });
  });
}
