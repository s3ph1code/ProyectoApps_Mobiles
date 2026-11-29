import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/community/domain/usecases/follow_topic.dart';
import 'package:doulapp/features/community/domain/usecases/get_community_categories.dart';
import 'package:doulapp/features/community/domain/usecases/get_followed_topics.dart';
import 'package:doulapp/features/community/domain/usecases/unfollow_topic.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_event.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fixtures.dart';

class MockGetCommunityCategories extends Mock
    implements GetCommunityCategories {}

class MockGetFollowedTopics extends Mock implements GetFollowedTopics {}

class MockFollowTopic extends Mock implements FollowTopic {}

class MockUnfollowTopic extends Mock implements UnfollowTopic {}

void main() {
  late MockGetCommunityCategories getCategories;
  late MockGetFollowedTopics getFollowedTopics;
  late MockFollowTopic followTopic;
  late MockUnfollowTopic unfollowTopic;

  TopicsBloc build() => TopicsBloc(
    getCommunityCategories: getCategories,
    getFollowedTopics: getFollowedTopics,
    followTopic: followTopic,
    unfollowTopic: unfollowTopic,
  );

  setUpAll(() => registerFallbackValue(const TopicParams(categoryId: 'cat-1')));

  setUp(() {
    getCategories = MockGetCommunityCategories();
    getFollowedTopics = MockGetFollowedTopics();
    followTopic = MockFollowTopic();
    unfollowTopic = MockUnfollowTopic();
    when(
      () => getCategories(const NoParams()),
    ).thenAnswer((_) async => const Right(testCategories));
    when(
      () => getFollowedTopics(const NoParams()),
    ).thenAnswer((_) async => const Right({'cat-1'}));
    when(
      () => followTopic(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
    when(
      () => unfollowTopic(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
  });

  group('cargar', () {
    blocTest<TopicsBloc, TopicsState>(
      'trae las categorías y los temas seguidos',
      build: build,
      act: (bloc) => bloc.add(const TopicsRequested()),
      expect: () => [
        const TopicsLoading(),
        const TopicsLoaded(categories: testCategories, followedIds: {'cat-1'}),
      ],
    );

    blocTest<TopicsBloc, TopicsState>(
      'si fallan los temas seguidos deja reintentar',
      build: build,
      setUp: () => when(
        () => getFollowedTopics(const NoParams()),
      ).thenAnswer((_) async => const Left(NetworkFailure())),
      act: (bloc) => bloc.add(const TopicsRequested()),
      expect: () => [
        const TopicsLoading(),
        TopicsFailure(const NetworkFailure().message),
      ],
    );
  });

  group('seguir y dejar de seguir', () {
    const cargado = TopicsLoaded(
      categories: testCategories,
      followedIds: {'cat-1'},
    );

    blocTest<TopicsBloc, TopicsState>(
      'seguir un tema se ve al instante',
      build: build,
      seed: () => cargado,
      act: (bloc) => bloc.add(const TopicFollowToggled('cat-2')),
      expect: () => [
        const TopicsLoaded(
          categories: testCategories,
          followedIds: {'cat-1', 'cat-2'},
        ),
      ],
      verify: (_) => verify(
        () => followTopic(const TopicParams(categoryId: 'cat-2')),
      ).called(1),
    );

    blocTest<TopicsBloc, TopicsState>(
      'dejar de seguir el que ya se seguía',
      build: build,
      seed: () => cargado,
      act: (bloc) => bloc.add(const TopicFollowToggled('cat-1')),
      expect: () => [
        const TopicsLoaded(categories: testCategories, followedIds: {}),
      ],
      verify: (_) => verify(
        () => unfollowTopic(const TopicParams(categoryId: 'cat-1')),
      ).called(1),
    );

    blocTest<TopicsBloc, TopicsState>(
      'si no se puede seguir vuelve atrás y avisa',
      build: build,
      setUp: () => when(
        () => followTopic(any()),
      ).thenAnswer((_) async => const Left(ServerFailure())),
      seed: () => cargado,
      act: (bloc) => bloc.add(const TopicFollowToggled('cat-2')),
      expect: () => [
        const TopicsLoaded(
          categories: testCategories,
          followedIds: {'cat-1', 'cat-2'},
        ),
        const TopicsLoaded(
          categories: testCategories,
          followedIds: {'cat-1'},
          noticeMessage: 'No pudimos seguir el tema. Inténtalo de nuevo.',
        ),
      ],
    );

    blocTest<TopicsBloc, TopicsState>(
      'si no se puede dejar de seguir vuelve atrás y avisa',
      build: build,
      setUp: () => when(
        () => unfollowTopic(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure())),
      seed: () => cargado,
      act: (bloc) => bloc.add(const TopicFollowToggled('cat-1')),
      expect: () => [
        const TopicsLoaded(categories: testCategories, followedIds: {}),
        const TopicsLoaded(
          categories: testCategories,
          followedIds: {'cat-1'},
          noticeMessage:
              'No pudimos dejar de seguir el tema. Inténtalo de nuevo.',
        ),
      ],
    );

    test('followed devuelve las categorías seguidas en orden', () {
      expect(cargado.followed.map((c) => c.id), ['cat-1']);
    });
  });

  blocTest<TopicsBloc, TopicsState>(
    'el aviso se puede quitar después de mostrarlo',
    build: build,
    seed: () => const TopicsLoaded(
      categories: testCategories,
      followedIds: {'cat-1'},
      noticeMessage: 'No pudimos seguir el tema. Inténtalo de nuevo.',
    ),
    act: (bloc) => bloc.add(const TopicsNoticeDismissed()),
    expect: () => [
      const TopicsLoaded(categories: testCategories, followedIds: {'cat-1'}),
    ],
  );
}
