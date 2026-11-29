import 'package:doulapp/core/theme/app_theme.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:doulapp/features/community/domain/entities/post.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_event.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_state.dart';
import 'package:doulapp/features/community/presentation/bloc/feed_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/feed_event.dart';
import 'package:doulapp/features/community/presentation/bloc/feed_state.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_event.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_state.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_event.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_state.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_event.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_state.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_event.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_state.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_event.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_state.dart';
import 'package:doulapp/features/community/presentation/pages/feed_page.dart';
import 'package:doulapp/features/community/presentation/pages/post_detail_page.dart';
import 'package:doulapp/features/community/presentation/widgets/post_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../community/fixtures.dart';

class MockFeedBloc extends MockBloc<FeedEvent, FeedState> implements FeedBloc {}

class MockPostDetailBloc extends MockBloc<PostDetailEvent, PostDetailState>
    implements PostDetailBloc {}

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

/// Los blocs de comunidad que el feed y el detalle esperan arriba en el árbol
/// (reacciones, guardadas, temas, compartir y comentarios), ya en reposo.
List<BlocProvider> communityProviders() {
  final reaction = MockReactionBloc();
  final saved = MockSavedPostsBloc();
  final topics = MockTopicsBloc();
  final share = MockSharePostBloc();
  final comments = MockCommentsBloc();
  when(() => reaction.state).thenReturn(const ReactionState());
  when(
    () => saved.state,
  ).thenReturn(const SavedPostsLoaded(posts: [], savedIds: {}));
  when(
    () => topics.state,
  ).thenReturn(const TopicsLoaded(categories: testCategories, followedIds: {}));
  when(() => share.state).thenReturn(const SharePostState());
  when(
    () => comments.state,
  ).thenReturn(const CommentsLoaded(postId: 'p2', comments: []));
  return [
    BlocProvider<ReactionBloc>.value(value: reaction),
    BlocProvider<SavedPostsBloc>.value(value: saved),
    BlocProvider<TopicsBloc>.value(value: topics),
    BlocProvider<SharePostBloc>.value(value: share),
    BlocProvider<CommentsBloc>.value(value: comments),
  ];
}

void main() {
  void usePhone(WidgetTester t) {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  // Solo las publicaciones ajenas llevan menú; la de `author-p1` es «mía».
  Widget? menuFor(BuildContext context, Post post) {
    if (post.authorId == 'author-p1') return null;
    return Icon(Icons.more_horiz_rounded, key: Key('menu_${post.id}'));
  }

  testWidgets('PostCard sin menú no muestra nada extra', (t) async {
    usePhone(t);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: PostCard(post: makePost('p1'))),
      ),
    );

    expect(find.byKey(const Key('menu_p1')), findsNothing);
  });

  testWidgets('PostCard muestra el menú en la esquina', (t) async {
    usePhone(t);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: PostCard(
            post: makePost('p1'),
            menu: const Icon(Icons.more_horiz_rounded, key: Key('menu_p1')),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('menu_p1')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('con nombre muy largo y el «⋯» real no hay desbordes', (t) async {
    usePhone(t);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: PostCard(
            post: makePost(
              'p1',
              authorName: 'María de los Ángeles Fernández de la Vega Ortiz',
            ),
            menu: IconButton(
              icon: const Icon(Icons.more_horiz_rounded),
              visualDensity: VisualDensity.compact,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );

    expect(t.takeException(), isNull);
    expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
  });

  testWidgets('el feed pone el menú solo en publicaciones ajenas', (t) async {
    usePhone(t);
    final bloc = MockFeedBloc();
    registerFallbackValue(const FeedRequested());
    when(() => bloc.state).thenReturn(
      FeedLoaded(
        categories: testCategories,
        posts: [makePost('p1'), makePost('p2')],
      ),
    );

    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<FeedBloc>.value(value: bloc),
            ...communityProviders(),
          ],
          child: FeedPage(postMenuBuilder: menuFor),
        ),
      ),
    );

    expect(find.byKey(const Key('menu_p1')), findsNothing);
    expect(find.byKey(const Key('menu_p2')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('el detalle muestra el menú de la publicación', (t) async {
    usePhone(t);
    final bloc = MockPostDetailBloc();
    when(() => bloc.state).thenReturn(PostDetailLoaded(post: makePost('p2')));

    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<PostDetailBloc>.value(value: bloc),
            ...communityProviders(),
          ],
          child: PostDetailPage(postId: 'p2', postMenuBuilder: menuFor),
        ),
      ),
    );

    expect(find.byKey(const Key('menu_p2')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
