import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/exceptions.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/community/data/datasources/community_remote_datasource.dart';
import 'package:doulapp/features/community/data/models/post_comment_model.dart';
import 'package:doulapp/features/community/data/models/post_model.dart';
import 'package:doulapp/features/community/data/repositories/community_repository_impl.dart';
import 'package:doulapp/features/community/domain/entities/post_type.dart';
import 'package:doulapp/features/community/domain/entities/post_visibility.dart';
import 'package:doulapp/features/community/domain/entities/reaction_type.dart';
import 'package:doulapp/features/community/domain/entities/share_channel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCommunityRemoteDataSource extends Mock
    implements CommunityRemoteDataSource {}

void main() {
  late MockCommunityRemoteDataSource dataSource;
  late CommunityRepositoryImpl repository;

  final model = PostModel(
    id: 'p1',
    authorId: 'author-1',
    type: PostType.message,
    body: 'Hola',
    visibility: PostVisibility.community,
    createdAt: DateTime.utc(2026, 11, 10),
  );

  setUp(() {
    dataSource = MockCommunityRemoteDataSource();
    repository = CommunityRepositoryImpl(remoteDataSource: dataSource);
  });

  test('getPosts devuelve las publicaciones en Right', () async {
    when(
      () => dataSource.fetchPosts(categoryId: 'cat-1', offset: 0, limit: 20),
    ).thenAnswer((_) async => [model]);

    final result = await repository.getPosts(
      categoryId: 'cat-1',
      offset: 0,
      limit: 20,
    );

    expect(result.getOrElse(() => []), [model]);
  });

  group('convierte las excepciones en Failure', () {
    final cases = <Exception, Failure>{
      const NotFoundException(): const PostNotFoundFailure(),
      const NetworkException('x'): const NetworkFailure(),
      const ServerException('x'): const ServerFailure(),
      const AuthException('x'): const UnauthenticatedFailure(),
      const UnauthenticatedException(): const UnauthenticatedFailure(),
    };

    cases.forEach((exception, failure) {
      test('${exception.runtimeType} → ${failure.runtimeType}', () async {
        when(() => dataSource.fetchPostById('p1')).thenThrow(exception);

        final result = await repository.getPostById('p1');

        expect(result, Left(failure));
      });
    });

    test('un error inesperado → UnexpectedFailure', () async {
      when(() => dataSource.fetchComments('p1')).thenThrow(StateError('x'));

      final result = await repository.getComments('p1');

      expect(result, const Left(UnexpectedFailure()));
    });
  });

  test(
    'createPost publica con los códigos de la base y devuelve la publicación',
    () async {
      when(
        () => dataSource.createPost(
          postType: 'question',
          body: 'Hola',
          visibility: 'public',
          categoryIds: ['cat-1'],
        ),
      ).thenAnswer((_) async => 'p1');
      when(() => dataSource.fetchPostById('p1')).thenAnswer((_) async => model);

      final result = await repository.createPost(
        type: PostType.question,
        body: 'Hola',
        visibility: PostVisibility.public,
        categoryIds: ['cat-1'],
      );

      expect(result, Right(model));
    },
  );

  test('createPost con error de red → NetworkFailure', () async {
    when(
      () => dataSource.createPost(
        postType: any(named: 'postType'),
        body: any(named: 'body'),
        visibility: any(named: 'visibility'),
        categoryIds: any(named: 'categoryIds'),
      ),
    ).thenThrow(const NetworkException('sin red'));

    final result = await repository.createPost(
      type: PostType.message,
      body: 'Hola',
      visibility: PostVisibility.community,
      categoryIds: ['cat-1'],
    );

    expect(result, const Left(NetworkFailure()));
  });

  test('addComment devuelve el comentario creado', () async {
    final comment = PostCommentModel(
      id: 'c1',
      postId: 'p1',
      authorId: 'author-1',
      authorName: 'Bea',
      body: 'Te acompaño',
      createdAt: DateTime.utc(2026, 11, 10, 16),
    );
    when(
      () => dataSource.insertComment(
        postId: 'p1',
        body: 'Te acompaño',
        parentCommentId: null,
      ),
    ).thenAnswer((_) async => comment);

    final result = await repository.addComment(
      postId: 'p1',
      body: 'Te acompaño',
    );

    expect(result, Right(comment));
  });

  test('addComment sin sesión → UnauthenticatedFailure', () async {
    when(
      () => dataSource.insertComment(
        postId: any(named: 'postId'),
        body: any(named: 'body'),
        parentCommentId: any(named: 'parentCommentId'),
      ),
    ).thenThrow(const UnauthenticatedException());

    final result = await repository.addComment(postId: 'p1', body: 'Hola');

    expect(result, const Left(UnauthenticatedFailure()));
  });

  test('setReaction envía el código que entiende la base', () async {
    when(
      () => dataSource.upsertReaction(postId: 'p1', reactionType: 'same'),
    ).thenAnswer((_) async {});

    final result = await repository.setReaction(
      postId: 'p1',
      type: ReactionType.same,
    );

    expect(result.isRight(), isTrue);
    verify(
      () => dataSource.upsertReaction(postId: 'p1', reactionType: 'same'),
    ).called(1);
  });

  test('removeReaction sin red → NetworkFailure', () async {
    when(
      () => dataSource.deleteReaction(any()),
    ).thenThrow(const NetworkException('sin red'));

    final result = await repository.removeReaction('p1');

    expect(result, const Left(NetworkFailure()));
  });

  test('getSavedPosts devuelve las guardadas', () async {
    when(() => dataSource.fetchSavedPosts()).thenAnswer((_) async => [model]);

    final result = await repository.getSavedPosts();

    expect(result.getOrElse(() => []), [model]);
  });

  test('savePost y unsavePost pasan el id al datasource', () async {
    when(() => dataSource.insertSavedPost('p1')).thenAnswer((_) async {});
    when(() => dataSource.deleteSavedPost('p1')).thenAnswer((_) async {});

    expect((await repository.savePost('p1')).isRight(), isTrue);
    expect((await repository.unsavePost('p1')).isRight(), isTrue);

    verify(() => dataSource.insertSavedPost('p1')).called(1);
    verify(() => dataSource.deleteSavedPost('p1')).called(1);
  });

  test('getSavedPosts sin sesión → UnauthenticatedFailure', () async {
    when(
      () => dataSource.fetchSavedPosts(),
    ).thenThrow(const UnauthenticatedException());

    final result = await repository.getSavedPosts();

    expect(result, const Left(UnauthenticatedFailure()));
  });

  test('getFollowedTopicIds devuelve los ids seguidos', () async {
    when(
      () => dataSource.fetchFollowedTopicIds(),
    ).thenAnswer((_) async => {'cat-1'});

    final result = await repository.getFollowedTopicIds();

    expect(result.getOrElse(() => {}), {'cat-1'});
  });

  test('followTopic y unfollowTopic pasan el tema al datasource', () async {
    when(() => dataSource.insertTopicFollow('cat-1')).thenAnswer((_) async {});
    when(() => dataSource.deleteTopicFollow('cat-1')).thenAnswer((_) async {});

    expect((await repository.followTopic('cat-1')).isRight(), isTrue);
    expect((await repository.unfollowTopic('cat-1')).isRight(), isTrue);

    verify(() => dataSource.insertTopicFollow('cat-1')).called(1);
    verify(() => dataSource.deleteTopicFollow('cat-1')).called(1);
  });

  test('sharePost envía el código del canal', () async {
    when(
      () => dataSource.insertPostShare(postId: 'p1', channel: 'whatsapp'),
    ).thenAnswer((_) async {});

    final result = await repository.sharePost(
      postId: 'p1',
      channel: ShareChannel.whatsapp,
    );

    expect(result.isRight(), isTrue);
    verify(
      () => dataSource.insertPostShare(postId: 'p1', channel: 'whatsapp'),
    ).called(1);
  });

  test('sharePost sin red → NetworkFailure', () async {
    when(
      () => dataSource.insertPostShare(
        postId: any(named: 'postId'),
        channel: any(named: 'channel'),
      ),
    ).thenThrow(const NetworkException('sin red'));

    final result = await repository.sharePost(
      postId: 'p1',
      channel: ShareChannel.link,
    );

    expect(result, const Left(NetworkFailure()));
  });
}
