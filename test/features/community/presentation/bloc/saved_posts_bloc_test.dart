import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/community/domain/usecases/get_saved_posts.dart';
import 'package:doulapp/features/community/domain/usecases/save_post.dart';
import 'package:doulapp/features/community/domain/usecases/unsave_post.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_event.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fixtures.dart';

class MockGetSavedPosts extends Mock implements GetSavedPosts {}

class MockSavePost extends Mock implements SavePost {}

class MockUnsavePost extends Mock implements UnsavePost {}

void main() {
  late MockGetSavedPosts getSavedPosts;
  late MockSavePost savePost;
  late MockUnsavePost unsavePost;

  final guardada = makePost('p1');
  final nueva = makePost('p2');

  SavedPostsBloc build() => SavedPostsBloc(
    getSavedPosts: getSavedPosts,
    savePost: savePost,
    unsavePost: unsavePost,
  );

  setUpAll(() {
    registerFallbackValue(const SavePostParams(postId: 'p1'));
    registerFallbackValue(const UnsavePostParams(postId: 'p1'));
  });

  setUp(() {
    getSavedPosts = MockGetSavedPosts();
    savePost = MockSavePost();
    unsavePost = MockUnsavePost();
    when(
      () => getSavedPosts(const NoParams()),
    ).thenAnswer((_) async => Right([guardada]));
    when(
      () => savePost(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
    when(
      () => unsavePost(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
  });

  group('cargar', () {
    blocTest<SavedPostsBloc, SavedPostsState>(
      'trae las guardadas y sus ids',
      build: build,
      act: (bloc) => bloc.add(const SavedPostsRequested()),
      expect: () => [
        const SavedPostsLoading(),
        SavedPostsLoaded(posts: [guardada], savedIds: const {'p1'}),
      ],
    );

    blocTest<SavedPostsBloc, SavedPostsState>(
      'si falla la consulta deja reintentar',
      build: build,
      setUp: () => when(
        () => getSavedPosts(const NoParams()),
      ).thenAnswer((_) async => const Left(NetworkFailure())),
      act: (bloc) => bloc.add(const SavedPostsRequested()),
      expect: () => [
        const SavedPostsLoading(),
        SavedPostsFailure(const NetworkFailure().message),
      ],
    );
  });

  group('guardar', () {
    blocTest<SavedPostsBloc, SavedPostsState>(
      'la publicación aparece de primera al instante',
      build: build,
      seed: () => SavedPostsLoaded(posts: [guardada], savedIds: const {'p1'}),
      act: (bloc) => bloc.add(PostSaveToggled(nueva)),
      expect: () => [
        SavedPostsLoaded(
          posts: [nueva, guardada],
          savedIds: const {'p1', 'p2'},
        ),
      ],
      verify: (_) =>
          verify(() => savePost(const SavePostParams(postId: 'p2'))).called(1),
    );

    blocTest<SavedPostsBloc, SavedPostsState>(
      'si no se puede guardar vuelve a la lista anterior y avisa',
      build: build,
      setUp: () => when(
        () => savePost(any()),
      ).thenAnswer((_) async => const Left(ServerFailure())),
      seed: () => SavedPostsLoaded(posts: [guardada], savedIds: const {'p1'}),
      act: (bloc) => bloc.add(PostSaveToggled(nueva)),
      expect: () => [
        SavedPostsLoaded(
          posts: [nueva, guardada],
          savedIds: const {'p1', 'p2'},
        ),
        SavedPostsLoaded(
          posts: [guardada],
          savedIds: const {'p1'},
          noticeMessage:
              'No pudimos guardar la publicación. Inténtalo de nuevo.',
        ),
      ],
    );
  });

  group('quitar de guardadas', () {
    blocTest<SavedPostsBloc, SavedPostsState>(
      'desaparece de la lista al instante',
      build: build,
      seed: () => SavedPostsLoaded(
        posts: [guardada, nueva],
        savedIds: const {'p1', 'p2'},
      ),
      act: (bloc) => bloc.add(PostSaveToggled(guardada)),
      expect: () => [
        SavedPostsLoaded(posts: [nueva], savedIds: const {'p2'}),
      ],
      verify: (_) => verify(
        () => unsavePost(const UnsavePostParams(postId: 'p1')),
      ).called(1),
    );

    blocTest<SavedPostsBloc, SavedPostsState>(
      'si no se puede quitar vuelve con su orden y avisa',
      build: build,
      setUp: () => when(
        () => unsavePost(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure())),
      seed: () => SavedPostsLoaded(
        posts: [guardada, nueva],
        savedIds: const {'p1', 'p2'},
      ),
      act: (bloc) => bloc.add(PostSaveToggled(guardada)),
      expect: () => [
        SavedPostsLoaded(posts: [nueva], savedIds: const {'p2'}),
        SavedPostsLoaded(
          posts: [guardada, nueva],
          savedIds: const {'p1', 'p2'},
          noticeMessage:
              'No pudimos quitarla de guardadas. Inténtalo de nuevo.',
        ),
      ],
    );
  });

  blocTest<SavedPostsBloc, SavedPostsState>(
    'sin la lista cargada no se guarda nada',
    build: build,
    act: (bloc) => bloc.add(PostSaveToggled(nueva)),
    expect: () => <SavedPostsState>[],
    verify: (_) => verifyNever(() => savePost(any())),
  );

  blocTest<SavedPostsBloc, SavedPostsState>(
    'el aviso se puede quitar después de mostrarlo',
    build: build,
    seed: () => SavedPostsLoaded(
      posts: [guardada],
      savedIds: const {'p1'},
      noticeMessage: 'No pudimos guardar la publicación. Inténtalo de nuevo.',
    ),
    act: (bloc) => bloc.add(const SavedPostsNoticeDismissed()),
    expect: () => [
      SavedPostsLoaded(posts: [guardada], savedIds: const {'p1'}),
    ],
  );
}
