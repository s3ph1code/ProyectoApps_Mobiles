import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/theme/app_theme.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/auth/domain/entities/auth_user.dart';
import 'package:doulapp/features/auth/domain/usecases/get_current_user.dart';
import 'package:doulapp/features/blocking/domain/usecases/block_params.dart';
import 'package:doulapp/features/blocking/domain/usecases/block_user.dart';
import 'package:doulapp/features/blocking/domain/usecases/unblock_user.dart';
import 'package:doulapp/features/blocking/presentation/bloc/block_user_bloc.dart';
import 'package:doulapp/features/blocking/presentation/widgets/block_user_menu.dart';
import 'package:doulapp/features/community/domain/entities/post_comment.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_event.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_state.dart';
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
import 'package:doulapp/features/community/presentation/pages/post_detail_page.dart';
import 'package:doulapp/features/moderation/domain/entities/content_report.dart';
import 'package:doulapp/features/moderation/domain/entities/report_reason.dart';
import 'package:doulapp/features/moderation/domain/entities/report_status.dart';
import 'package:doulapp/features/moderation/domain/entities/reported_content.dart';
import 'package:doulapp/features/moderation/domain/usecases/report_content.dart';
import 'package:doulapp/features/moderation/presentation/bloc/report_bloc.dart';
import 'package:doulapp/features/moderation/presentation/widgets/report_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../community/fixtures.dart';

class MockReportContent extends Mock implements ReportContent {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockBlockUser extends Mock implements BlockUser {}

class MockUnblockUser extends Mock implements UnblockUser {}

class MockPostDetailBloc extends MockBloc<PostDetailEvent, PostDetailState>
    implements PostDetailBloc {}

class MockCommentsBloc extends MockBloc<CommentsEvent, CommentsState>
    implements CommentsBloc {}

class MockReactionBloc extends MockBloc<ReactionEvent, ReactionState>
    implements ReactionBloc {}

class MockSavedPostsBloc extends MockBloc<SavedPostsEvent, SavedPostsState>
    implements SavedPostsBloc {}

class MockSharePostBloc extends MockBloc<SharePostEvent, SharePostState>
    implements SharePostBloc {}

void main() {
  late MockReportContent reportContent;

  final createdReport = ContentReport(
    id: 'rep-1',
    reason: ReportReason.spam,
    details: 'Publicidad',
    status: ReportStatus.pending,
    createdAt: DateTime.utc(2026, 11, 20),
    content: const ReportedContent(
      kind: ReportedContentKind.post,
      id: 'p1',
      body: 'Hola',
      authorId: 'author-2',
    ),
  );

  void usePhone(WidgetTester t) {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const BlockParams(blockerId: 'a', blockedId: 'b'));
    registerFallbackValue(
      const ReportContentParams(
        postId: 'p1',
        reason: ReportReason.spam,
        contentAuthorId: 'author-2',
      ),
    );
  });

  setUp(() {
    reportContent = MockReportContent();
    when(
      () => reportContent(any()),
    ).thenAnswer((_) async => Right(createdReport));
  });

  Widget wrapSheet({String? postId = 'p1', String? commentId}) {
    final bloc = ReportBloc(reportContent: reportContent);
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: BlocProvider.value(
          value: bloc,
          child: ReportSheet(
            postId: postId,
            commentId: commentId,
            contentAuthorId: 'author-2',
            contentBody: 'Texto reportado',
          ),
        ),
      ),
    );
  }

  testWidgets('muestra los cinco motivos, detalles opcionales y no desborda en 390×844', (
    t,
  ) async {
    usePhone(t);
    await t.pumpWidget(wrapSheet());

    expect(find.text('Reportar publicación'), findsOneWidget);
    for (final reason in ReportReason.values) {
      expect(find.text(reason.label), findsOneWidget);
    }
    expect(find.byKey(const Key('report_details_field')), findsOneWidget);
    expect(find.text('Enviar reporte'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('al elegir motivo, detallar y enviar muestra confirmación clara', (
    t,
  ) async {
    usePhone(t);
    await t.pumpWidget(wrapSheet());

    await t.tap(find.byKey(const Key('report_reason_spam')));
    await t.enterText(
      find.byKey(const Key('report_details_field')),
      'Publicidad',
    );
    await t.ensureVisible(find.byKey(const Key('report_submit_button')));
    await t.tap(find.byKey(const Key('report_submit_button')));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('report_confirmation_view')), findsOneWidget);
    expect(find.text('Gracias por avisarnos'), findsOneWidget);
    expect(find.text('Entendido'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('si falla el envío muestra el error y permite reintentar', (
    t,
  ) async {
    usePhone(t);
    var calls = 0;
    when(() => reportContent(any())).thenAnswer((_) async {
      calls++;
      if (calls == 1) return const Left(NetworkFailure());
      return Right(createdReport);
    });

    await t.pumpWidget(wrapSheet(postId: null, commentId: 'c1'));
    expect(find.text('Reportar comentario'), findsOneWidget);

    await t.tap(find.byKey(const Key('report_reason_harassment')));
    await t.ensureVisible(find.byKey(const Key('report_submit_button')));
    await t.tap(find.byKey(const Key('report_submit_button')));
    await t.pumpAndSettle();

    expect(find.text(const NetworkFailure().message), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    await t.ensureVisible(find.byKey(const Key('report_submit_button')));
    await t.tap(find.byKey(const Key('report_submit_button')));
    await t.pumpAndSettle();

    expect(find.text('Gracias por avisarnos'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('el menú de contenido ajeno muestra «Reportar» y abre la hoja', (
    t,
  ) async {
    usePhone(t);
    final getCurrentUser = MockGetCurrentUser();
    final blockUser = MockBlockUser();
    final unblockUser = MockUnblockUser();
    when(() => getCurrentUser(any())).thenAnswer(
      (_) async => const Right(AuthUser(id: 'me', email: 'me@doulapp.co')),
    );
    final blockBloc = BlockUserBloc(
      getCurrentUser: getCurrentUser,
      blockUser: blockUser,
      unblockUser: unblockUser,
    );
    addTearDown(blockBloc.close);

    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider.value(
          value: blockBloc,
          child: Scaffold(
            body: Builder(
              builder: (context) => BlockUserMenu(
                authorId: 'author-2',
                authorName: 'Ana',
                onReport: () => ReportSheet.show(
                  context,
                  bloc: ReportBloc(reportContent: reportContent),
                  postId: 'p1',
                  contentAuthorId: 'author-2',
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await t.tap(find.byKey(const Key('block_menu_author-2')));
    await t.pumpAndSettle();
    expect(find.text('Reportar'), findsOneWidget);
    expect(find.text('Bloquear a Ana'), findsOneWidget);

    await t.tap(find.byKey(const Key('report_menu_option')));
    await t.pumpAndSettle();
    expect(find.text('Reportar publicación'), findsOneWidget);
  });

  testWidgets('PostDetailPage muestra el menú solo en comentarios ajenos', (
    t,
  ) async {
    usePhone(t);
    final detailBloc = MockPostDetailBloc();
    final commentsBloc = MockCommentsBloc();
    final reactionBloc = MockReactionBloc();
    final savedBloc = MockSavedPostsBloc();
    final shareBloc = MockSharePostBloc();

    final ownComment = PostComment(
      id: 'c-own',
      postId: 'p1',
      authorId: 'me',
      authorName: 'Yo',
      body: 'Mi propio comentario',
      createdAt: DateTime.utc(2026, 11, 20),
    );
    final otherComment = PostComment(
      id: 'c-other',
      postId: 'p1',
      authorId: 'author-2',
      authorName: 'Otra',
      body: 'Comentario ajeno',
      createdAt: DateTime.utc(2026, 11, 20),
    );

    when(
      () => detailBloc.state,
    ).thenReturn(PostDetailLoaded(post: makePost('p1')));
    when(() => commentsBloc.state).thenReturn(
      CommentsLoaded(postId: 'p1', comments: [ownComment, otherComment]),
    );
    when(() => reactionBloc.state).thenReturn(const ReactionState());
    when(
      () => savedBloc.state,
    ).thenReturn(const SavedPostsLoaded(posts: [], savedIds: {}));
    when(() => shareBloc.state).thenReturn(const SharePostState());

    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<PostDetailBloc>.value(value: detailBloc),
            BlocProvider<CommentsBloc>.value(value: commentsBloc),
            BlocProvider<ReactionBloc>.value(value: reactionBloc),
            BlocProvider<SavedPostsBloc>.value(value: savedBloc),
            BlocProvider<SharePostBloc>.value(value: shareBloc),
          ],
          child: PostDetailPage(
            postId: 'p1',
            commentMenuBuilder: (_, comment) => comment.authorId == 'me'
                ? null
                : Icon(
                    Icons.more_horiz_rounded,
                    key: Key('comment_menu_${comment.id}'),
                  ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('comment_menu_c-own')), findsNothing);
    expect(find.byKey(const Key('comment_menu_c-other')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
