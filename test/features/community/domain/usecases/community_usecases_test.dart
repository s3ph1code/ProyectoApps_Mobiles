import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/community/domain/entities/post_type.dart';
import 'package:doulapp/features/community/domain/entities/post_visibility.dart';
import 'package:doulapp/features/community/domain/entities/reaction_type.dart';
import 'package:doulapp/features/community/domain/entities/share_channel.dart';
import 'package:doulapp/features/community/domain/repositories/community_repository.dart';
import 'package:doulapp/features/community/domain/usecases/add_comment.dart';
import 'package:doulapp/features/community/domain/usecases/create_post.dart';
import 'package:doulapp/features/community/domain/usecases/get_community_categories.dart';
import 'package:doulapp/features/community/domain/usecases/get_post_by_id.dart';
import 'package:doulapp/features/community/domain/usecases/get_post_comments.dart';
import 'package:doulapp/features/community/domain/usecases/get_posts.dart';
import 'package:doulapp/features/community/domain/usecases/follow_topic.dart';
import 'package:doulapp/features/community/domain/usecases/get_followed_topics.dart';
import 'package:doulapp/features/community/domain/usecases/get_saved_posts.dart';
import 'package:doulapp/features/community/domain/usecases/share_post.dart';
import 'package:doulapp/features/community/domain/usecases/unfollow_topic.dart';
import 'package:doulapp/features/community/domain/usecases/save_post.dart';
import 'package:doulapp/features/community/domain/usecases/unsave_post.dart';
import 'package:doulapp/features/community/domain/usecases/remove_reaction.dart';
import 'package:doulapp/features/community/domain/usecases/set_reaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fixtures.dart';

class MockCommunityRepository extends Mock implements CommunityRepository {}

void main() {
  late MockCommunityRepository repository;

  setUpAll(() {
    registerFallbackValue(PostType.message);
    registerFallbackValue(PostVisibility.community);
    registerFallbackValue(ReactionType.support);
    registerFallbackValue(ShareChannel.link);
  });

  setUp(() => repository = MockCommunityRepository());

  group('GetCommunityCategories', () {
    test('devuelve las categorías del repositorio', () async {
      when(
        () => repository.getCategories(),
      ).thenAnswer((_) async => const Right(testCategories));

      final result = await GetCommunityCategories(repository)(const NoParams());

      expect(result, const Right(testCategories));
    });
  });

  group('GetPosts', () {
    setUp(() {
      when(
        () => repository.getPosts(
          categoryId: any(named: 'categoryId'),
          categoryIds: any(named: 'categoryIds'),
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => Right(makePosts(2)));
    });

    test('pide páginas de 20 desde el desplazamiento indicado', () async {
      await GetPosts(repository)(
        const GetPostsParams(categoryId: 'cat-1', offset: 40),
      );

      verify(
        () => repository.getPosts(
          categoryId: 'cat-1',
          categoryIds: null,
          offset: 40,
          limit: 20,
        ),
      ).called(1);
    });

    test('una categoría en blanco equivale a «Todas»', () async {
      await GetPosts(repository)(const GetPostsParams(categoryId: '  '));

      verify(
        () => repository.getPosts(
          categoryId: null,
          categoryIds: null,
          offset: 0,
          limit: 20,
        ),
      ).called(1);
    });

    test('un desplazamiento negativo empieza desde el principio', () async {
      await GetPosts(repository)(const GetPostsParams(offset: -5));

      verify(
        () => repository.getPosts(
          categoryId: null,
          categoryIds: null,
          offset: 0,
          limit: 20,
        ),
      ).called(1);
    });
  });

  group('GetPostById', () {
    test('un id vacío no consulta y responde que no existe', () async {
      final result = await GetPostById(repository)(
        const GetPostByIdParams(postId: ' '),
      );

      expect(result, const Left(PostNotFoundFailure()));
      verifyNever(() => repository.getPostById(any()));
    });

    test('consulta el id sin espacios', () async {
      final post = makePost('p1');
      when(
        () => repository.getPostById('p1'),
      ).thenAnswer((_) async => Right(post));

      final result = await GetPostById(repository)(
        const GetPostByIdParams(postId: ' p1 '),
      );

      expect(result, Right(post));
    });
  });

  group('GetPostComments', () {
    test('ordena cada comentario seguido de sus respuestas', () async {
      when(() => repository.getComments('p0')).thenAnswer(
        (_) async => Right([
          makeComment('c3', minute: 3),
          makeComment('r1', parent: 'c1', minute: 2),
          makeComment('c1', minute: 1),
          makeComment('r2', parent: 'r1', minute: 4),
        ]),
      );

      final result = await GetPostComments(repository)(
        const GetPostCommentsParams(postId: 'p0'),
      );

      final ids = result.getOrElse(() => []).map((c) => c.id).toList();
      expect(ids, ['c1', 'r1', 'r2', 'c3']);
    });

    test('una respuesta sin su comentario original no se pierde', () {
      final ordered = GetPostComments.threadComments([
        makeComment('r1', parent: 'oculto', minute: 2),
        makeComment('c1', minute: 1),
      ]);

      expect(ordered.map((c) => c.id), ['c1', 'r1']);
    });

    test('propaga el error del repositorio', () async {
      when(
        () => repository.getComments('p0'),
      ).thenAnswer((_) async => const Left(NetworkFailure()));

      final result = await GetPostComments(repository)(
        const GetPostCommentsParams(postId: 'p0'),
      );

      expect(result, const Left(NetworkFailure()));
    });
  });

  group('CreatePost', () {
    late CreatePost createPost;

    CreatePostParams params({
      String body = 'Hoy salí a caminar.',
      List<String> categoryIds = const ['cat-1'],
    }) {
      return CreatePostParams(
        type: PostType.experience,
        body: body,
        visibility: PostVisibility.public,
        categoryIds: categoryIds,
      );
    }

    setUp(() {
      createPost = CreatePost(repository);
      when(
        () => repository.createPost(
          type: any(named: 'type'),
          body: any(named: 'body'),
          visibility: any(named: 'visibility'),
          categoryIds: any(named: 'categoryIds'),
        ),
      ).thenAnswer((_) async => Right(makePost('nuevo')));
    });

    test('un texto vacío o en blanco no se publica', () async {
      final result = await createPost(params(body: '   \n '));

      expect(result, const Left(EmptyPostBodyFailure()));
      verifyNever(
        () => repository.createPost(
          type: any(named: 'type'),
          body: any(named: 'body'),
          visibility: any(named: 'visibility'),
          categoryIds: any(named: 'categoryIds'),
        ),
      );
    });

    test('más de 2000 caracteres no se publica', () async {
      final result = await createPost(params(body: 'a' * 2001));

      expect(result, const Left(PostBodyTooLongFailure()));
    });

    test('exactamente 2000 caracteres sí se publica', () async {
      final result = await createPost(params(body: 'a' * 2000));

      expect(result.isRight(), isTrue);
    });

    test('sin categoría no se publica', () async {
      final result = await createPost(params(categoryIds: const []));

      expect(result, const Left(PostCategoryRequiredFailure()));
    });

    test(
      'envía el texto sin espacios sobrantes y sin categorías repetidas',
      () async {
        await createPost(
          params(
            body: '  Hoy salí a caminar.  ',
            categoryIds: ['cat-1', 'cat-1', 'cat-2'],
          ),
        );

        verify(
          () => repository.createPost(
            type: PostType.experience,
            body: 'Hoy salí a caminar.',
            visibility: PostVisibility.public,
            categoryIds: ['cat-1', 'cat-2'],
          ),
        ).called(1);
      },
    );
  });

  group('AddComment', () {
    late AddComment addComment;

    setUp(() {
      addComment = AddComment(repository);
      when(
        () => repository.addComment(
          postId: any(named: 'postId'),
          body: any(named: 'body'),
          parentCommentId: any(named: 'parentCommentId'),
        ),
      ).thenAnswer((_) async => Right(makeComment('nuevo')));
    });

    void verifyNoEnvio() {
      verifyNever(
        () => repository.addComment(
          postId: any(named: 'postId'),
          body: any(named: 'body'),
          parentCommentId: any(named: 'parentCommentId'),
        ),
      );
    }

    test('un comentario vacío o en blanco no se envía', () async {
      final result = await addComment(
        const AddCommentParams(postId: 'p0', body: '   \n '),
      );

      expect(result, const Left(EmptyCommentBodyFailure()));
      verifyNoEnvio();
    });

    test('más de 1000 caracteres no se envía', () async {
      final result = await addComment(
        AddCommentParams(postId: 'p0', body: 'a' * 1001),
      );

      expect(result, const Left(CommentBodyTooLongFailure()));
      verifyNoEnvio();
    });

    test('exactamente 1000 caracteres sí se envía', () async {
      final result = await addComment(
        AddCommentParams(postId: 'p0', body: 'a' * 1000),
      );

      expect(result.isRight(), isTrue);
    });

    test('envía el texto sin espacios sobrantes', () async {
      await addComment(
        const AddCommentParams(postId: 'p0', body: '  Te acompaño.  '),
      );

      verify(
        () => repository.addComment(
          postId: 'p0',
          body: 'Te acompaño.',
          parentCommentId: null,
        ),
      ).called(1);
    });

    test('una respuesta viaja con el comentario al que responde', () async {
      await addComment(
        const AddCommentParams(
          postId: 'p0',
          body: 'Me pasa igual',
          parentCommentId: 'c1',
        ),
      );

      verify(
        () => repository.addComment(
          postId: 'p0',
          body: 'Me pasa igual',
          parentCommentId: 'c1',
        ),
      ).called(1);
    });
  });

  group('SetReaction', () {
    setUp(() {
      when(
        () => repository.setReaction(
          postId: any(named: 'postId'),
          type: any(named: 'type'),
        ),
      ).thenAnswer((_) async => const Right<Failure, void>(null));
    });

    test('guarda la reacción con el id sin espacios', () async {
      await SetReaction(repository)(
        const SetReactionParams(postId: ' p1 ', type: ReactionType.support),
      );

      verify(
        () => repository.setReaction(postId: 'p1', type: ReactionType.support),
      ).called(1);
    });

    test('un id vacío no consulta y responde que no existe', () async {
      final result = await SetReaction(repository)(
        const SetReactionParams(postId: '  ', type: ReactionType.thanks),
      );

      expect(result, const Left(PostNotFoundFailure()));
      verifyNever(
        () => repository.setReaction(
          postId: any(named: 'postId'),
          type: any(named: 'type'),
        ),
      );
    });
  });

  group('RemoveReaction', () {
    setUp(() {
      when(
        () => repository.removeReaction(any()),
      ).thenAnswer((_) async => const Right<Failure, void>(null));
    });

    test('quita la reacción con el id sin espacios', () async {
      await RemoveReaction(repository)(
        const RemoveReactionParams(postId: ' p1 '),
      );

      verify(() => repository.removeReaction('p1')).called(1);
    });

    test('un id vacío no consulta y responde que no existe', () async {
      final result = await RemoveReaction(repository)(
        const RemoveReactionParams(postId: ''),
      );

      expect(result, const Left(PostNotFoundFailure()));
      verifyNever(() => repository.removeReaction(any()));
    });
  });

  group('guardadas', () {
    setUp(() {
      when(
        () => repository.getSavedPosts(),
      ).thenAnswer((_) async => Right(makePosts(2)));
      when(
        () => repository.savePost(any()),
      ).thenAnswer((_) async => const Right<Failure, void>(null));
      when(
        () => repository.unsavePost(any()),
      ).thenAnswer((_) async => const Right<Failure, void>(null));
    });

    test('GetSavedPosts devuelve las del repositorio', () async {
      final result = await GetSavedPosts(repository)(const NoParams());

      expect(result.getOrElse(() => []).length, 2);
    });

    test('SavePost guarda con el id sin espacios', () async {
      await SavePost(repository)(const SavePostParams(postId: ' p1 '));

      verify(() => repository.savePost('p1')).called(1);
    });

    test('UnsavePost quita con el id sin espacios', () async {
      await UnsavePost(repository)(const UnsavePostParams(postId: ' p1 '));

      verify(() => repository.unsavePost('p1')).called(1);
    });

    test('un id vacío no consulta y responde que no existe', () async {
      expect(
        await SavePost(repository)(const SavePostParams(postId: ' ')),
        const Left(PostNotFoundFailure()),
      );
      expect(
        await UnsavePost(repository)(const UnsavePostParams(postId: '')),
        const Left(PostNotFoundFailure()),
      );
      verifyNever(() => repository.savePost(any()));
      verifyNever(() => repository.unsavePost(any()));
    });
  });

  group('temas seguidos', () {
    setUp(() {
      when(
        () => repository.getFollowedTopicIds(),
      ).thenAnswer((_) async => const Right({'cat-1'}));
      when(
        () => repository.followTopic(any()),
      ).thenAnswer((_) async => const Right<Failure, void>(null));
      when(
        () => repository.unfollowTopic(any()),
      ).thenAnswer((_) async => const Right<Failure, void>(null));
    });

    test('GetFollowedTopics devuelve los ids seguidos', () async {
      final result = await GetFollowedTopics(repository)(const NoParams());

      expect(result.getOrElse(() => {}), {'cat-1'});
    });

    test('FollowTopic y UnfollowTopic usan el id sin espacios', () async {
      await FollowTopic(repository)(const TopicParams(categoryId: ' cat-2 '));
      await UnfollowTopic(repository)(const TopicParams(categoryId: ' cat-1 '));

      verify(() => repository.followTopic('cat-2')).called(1);
      verify(() => repository.unfollowTopic('cat-1')).called(1);
    });

    test('un tema vacío no consulta y responde que no existe', () async {
      expect(
        await FollowTopic(repository)(const TopicParams(categoryId: ' ')),
        const Left(TopicNotFoundFailure()),
      );
      expect(
        await UnfollowTopic(repository)(const TopicParams(categoryId: '')),
        const Left(TopicNotFoundFailure()),
      );
      verifyNever(() => repository.followTopic(any()));
      verifyNever(() => repository.unfollowTopic(any()));
    });
  });

  group('SharePost', () {
    setUp(() {
      when(
        () => repository.sharePost(
          postId: any(named: 'postId'),
          channel: any(named: 'channel'),
        ),
      ).thenAnswer((_) async => const Right<Failure, void>(null));
    });

    test('registra el canal por el que se compartió', () async {
      await SharePost(repository)(
        const SharePostParams(postId: ' p1 ', channel: ShareChannel.whatsapp),
      );

      verify(
        () =>
            repository.sharePost(postId: 'p1', channel: ShareChannel.whatsapp),
      ).called(1);
    });

    test('un id vacío no consulta y responde que no existe', () async {
      final result = await SharePost(repository)(
        const SharePostParams(postId: '', channel: ShareChannel.link),
      );

      expect(result, const Left(PostNotFoundFailure()));
      verifyNever(
        () => repository.sharePost(
          postId: any(named: 'postId'),
          channel: any(named: 'channel'),
        ),
      );
    });
  });

  group('GetPosts con varios temas', () {
    setUp(() {
      when(
        () => repository.getPosts(
          categoryId: any(named: 'categoryId'),
          categoryIds: any(named: 'categoryIds'),
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => Right(makePosts(1)));
    });

    test('pide las publicaciones de cualquiera de los temas', () async {
      await GetPosts(repository)(
        const GetPostsParams(categoryIds: ['cat-1', ' cat-2 ', 'cat-1', ' ']),
      );

      verify(
        () => repository.getPosts(
          categoryId: null,
          categoryIds: ['cat-1', 'cat-2'],
          offset: 0,
          limit: 20,
        ),
      ).called(1);
    });

    test('una lista vacía de temas equivale a «Todas»', () async {
      await GetPosts(repository)(const GetPostsParams(categoryIds: []));

      verify(
        () => repository.getPosts(
          categoryId: null,
          categoryIds: null,
          offset: 0,
          limit: 20,
        ),
      ).called(1);
    });
  });
}
