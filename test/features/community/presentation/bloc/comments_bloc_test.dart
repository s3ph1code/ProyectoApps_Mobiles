import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/community/domain/entities/post_comment.dart';
import 'package:doulapp/features/community/domain/usecases/add_comment.dart';
import 'package:doulapp/features/community/domain/usecases/get_post_comments.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_event.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fixtures.dart';

class MockGetPostComments extends Mock implements GetPostComments {}

class MockAddComment extends Mock implements AddComment {}

void main() {
  late MockGetPostComments getPostComments;
  late MockAddComment addComment;

  final root = makeComment('c1');
  final reply = makeComment('r1', parent: 'c1', minute: 1);
  final loadedComments = [root, reply];

  CommentsBloc build() =>
      CommentsBloc(getPostComments: getPostComments, addComment: addComment);

  /// Un bloc ya cargado, listo para comentar o responder.
  Future<CommentsBloc> loaded() async {
    final bloc = build();
    bloc.add(const CommentsRequested('p0'));
    await bloc.stream.firstWhere((s) => s is CommentsLoaded);
    return bloc;
  }

  setUpAll(() {
    registerFallbackValue(
      const AddCommentParams(postId: 'p0', body: 'x'),
    );
  });

  setUp(() {
    getPostComments = MockGetPostComments();
    addComment = MockAddComment();
    when(
      () => getPostComments(const GetPostCommentsParams(postId: 'p0')),
    ).thenAnswer((_) async => Right(loadedComments));
  });

  group('cargar', () {
    blocTest<CommentsBloc, CommentsState>(
      'trae los comentarios de la publicación',
      build: build,
      act: (bloc) => bloc.add(const CommentsRequested('p0')),
      expect: () => [
        const CommentsLoading(),
        CommentsLoaded(postId: 'p0', comments: loadedComments),
      ],
    );

    blocTest<CommentsBloc, CommentsState>(
      'si falla la consulta deja reintentar',
      build: build,
      setUp: () => when(
        () => getPostComments(const GetPostCommentsParams(postId: 'p0')),
      ).thenAnswer((_) async => const Left(NetworkFailure())),
      act: (bloc) => bloc.add(const CommentsRequested('p0')),
      expect: () => [
        const CommentsLoading(),
        CommentsFailure(const NetworkFailure().message),
      ],
    );
  });

  group('comentar', () {
    final nuevo = makeComment('c2', minute: 5);

    blocTest<CommentsBloc, CommentsState>(
      'envía el comentario y lo agrega a la conversación',
      build: build,
      setUp: () => when(() => addComment(any())).thenAnswer(
        (_) async => Right(nuevo),
      ),
      seed: () => CommentsLoaded(postId: 'p0', comments: loadedComments),
      act: (bloc) => bloc.add(const CommentSubmitted('Gracias por contarlo')),
      expect: () => [
        CommentsLoaded(
          postId: 'p0',
          comments: loadedComments,
          isSending: true,
        ),
        CommentsLoaded(postId: 'p0', comments: [root, reply, nuevo]),
      ],
      verify: (_) => verify(
        () => addComment(
          const AddCommentParams(
            postId: 'p0',
            body: 'Gracias por contarlo',
            parentCommentId: null,
          ),
        ),
      ).called(1),
    );

    blocTest<CommentsBloc, CommentsState>(
      'si el envío falla conserva a quién se responde y avisa',
      build: build,
      setUp: () => when(
        () => addComment(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure())),
      seed: () => CommentsLoaded(
        postId: 'p0',
        comments: loadedComments,
        replyingTo: root,
      ),
      act: (bloc) => bloc.add(const CommentSubmitted('Te acompaño')),
      expect: () => [
        CommentsLoaded(
          postId: 'p0',
          comments: loadedComments,
          replyingTo: root,
          isSending: true,
        ),
        CommentsLoaded(
          postId: 'p0',
          comments: loadedComments,
          replyingTo: root,
          sendError: const NetworkFailure().message,
        ),
      ],
    );

    blocTest<CommentsBloc, CommentsState>(
      'no envía dos veces mientras está enviando',
      build: build,
      seed: () => CommentsLoaded(
        postId: 'p0',
        comments: loadedComments,
        isSending: true,
      ),
      act: (bloc) => bloc.add(const CommentSubmitted('Otra vez')),
      expect: () => <CommentsState>[],
      verify: (_) => verifyNever(() => addComment(any())),
    );
  });

  group('responder', () {
    blocTest<CommentsBloc, CommentsState>(
      'responder a un comentario lo cuelga de ese comentario',
      build: build,
      setUp: () => when(() => addComment(any())).thenAnswer(
        (_) async => Right(makeComment('r2', parent: 'c1', minute: 6)),
      ),
      seed: () => CommentsLoaded(
        postId: 'p0',
        comments: loadedComments,
        replyingTo: root,
      ),
      act: (bloc) => bloc.add(const CommentSubmitted('Me pasó igual')),
      verify: (_) => verify(
        () => addComment(
          const AddCommentParams(
            postId: 'p0',
            body: 'Me pasó igual',
            parentCommentId: 'c1',
          ),
        ),
      ).called(1),
    );

    blocTest<CommentsBloc, CommentsState>(
      'responder a una respuesta cuelga del comentario original: un solo nivel',
      build: build,
      setUp: () => when(() => addComment(any())).thenAnswer(
        (_) async => Right(makeComment('r3', parent: 'c1', minute: 7)),
      ),
      seed: () => CommentsLoaded(
        postId: 'p0',
        comments: loadedComments,
        replyingTo: reply,
      ),
      act: (bloc) => bloc.add(const CommentSubmitted('Yo también')),
      verify: (_) => verify(
        () => addComment(
          const AddCommentParams(
            postId: 'p0',
            body: 'Yo también',
            parentCommentId: 'c1',
          ),
        ),
      ).called(1),
    );

    test('al enviar bien se deja de responder', () async {
      when(() => addComment(any())).thenAnswer(
        (_) async => Right(makeComment('r4', parent: 'c1', minute: 8)),
      );
      final bloc = await loaded();

      bloc.add(CommentReplyStarted(root));
      await bloc.stream.firstWhere(
        (s) => s is CommentsLoaded && s.replyingTo == root,
      );

      bloc.add(const CommentSubmitted('Gracias'));
      final state = await bloc.stream.firstWhere(
        (s) => s is CommentsLoaded && !s.isSending,
      );

      expect((state as CommentsLoaded).replyingTo, isNull);
      await bloc.close();
    });

    test('se puede cancelar la respuesta y volver a comentar la publicación',
        () async {
      final bloc = await loaded();

      bloc.add(CommentReplyStarted(root));
      await bloc.stream.firstWhere(
        (s) => s is CommentsLoaded && s.replyingTo != null,
      );

      bloc.add(const CommentReplyCancelled());
      final state = await bloc.stream.firstWhere(
        (s) => s is CommentsLoaded && s.replyingTo == null,
      );

      expect((state as CommentsLoaded).replyingTo, isNull);
      await bloc.close();
    });
  });

  blocTest<CommentsBloc, CommentsState>(
    'el aviso de error se puede quitar después de mostrarlo',
    build: build,
    seed: () => CommentsLoaded(
      postId: 'p0',
      comments: loadedComments,
      sendError: 'No se pudo enviar.',
    ),
    act: (bloc) => bloc.add(const CommentSendErrorDismissed()),
    expect: () => [
      CommentsLoaded(postId: 'p0', comments: loadedComments),
    ],
  );

  test(
    'la respuesta enviada queda bajo su comentario, no al final de la lista',
    () async {
      final otro = makeComment('c3', minute: 2);
      final respuesta = makeComment('r9', parent: 'c1', minute: 9);
      when(
        () => getPostComments(const GetPostCommentsParams(postId: 'p0')),
      ).thenAnswer((_) async => Right(<PostComment>[root, otro]));
      when(
        () => addComment(any()),
      ).thenAnswer((_) async => Right(respuesta));

      final bloc = await loaded();
      bloc.add(CommentReplyStarted(root));
      await bloc.stream.firstWhere(
        (s) => s is CommentsLoaded && s.replyingTo != null,
      );

      bloc.add(const CommentSubmitted('Aquí estoy'));
      final state =
          await bloc.stream.firstWhere(
                (s) => s is CommentsLoaded && !s.isSending,
              )
              as CommentsLoaded;

      expect(state.comments.map((c) => c.id), ['c1', 'r9', 'c3']);
      await bloc.close();
    },
  );
}
