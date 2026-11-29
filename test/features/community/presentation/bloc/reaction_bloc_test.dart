import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/community/domain/entities/reaction_type.dart';
import 'package:doulapp/features/community/domain/usecases/remove_reaction.dart';
import 'package:doulapp/features/community/domain/usecases/set_reaction.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_event.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fixtures.dart';

class MockSetReaction extends Mock implements SetReaction {}

class MockRemoveReaction extends Mock implements RemoveReaction {}

void main() {
  late MockSetReaction setReaction;
  late MockRemoveReaction removeReaction;

  ReactionBloc build() =>
      ReactionBloc(setReaction: setReaction, removeReaction: removeReaction);

  setUpAll(() {
    registerFallbackValue(
      const SetReactionParams(postId: 'p0', type: ReactionType.support),
    );
    registerFallbackValue(const RemoveReactionParams(postId: 'p0'));
  });

  setUp(() {
    setReaction = MockSetReaction();
    removeReaction = MockRemoveReaction();
    when(
      () => setReaction(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
    when(
      () => removeReaction(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
  });

  group('reaccionar por primera vez', () {
    final post = makePost('p1', reactions: 3);

    blocTest<ReactionBloc, ReactionState>(
      'suma uno al total al instante y guarda la reacción',
      build: build,
      act: (bloc) =>
          bloc.add(ReactionToggled(post: post, type: ReactionType.support)),
      expect: () => [
        const ReactionState(
          changed: {'p1': PostReaction(mine: ReactionType.support, count: 4)},
        ),
      ],
      verify: (_) => verify(
        () => setReaction(
          const SetReactionParams(postId: 'p1', type: ReactionType.support),
        ),
      ).called(1),
    );

    blocTest<ReactionBloc, ReactionState>(
      'si no se puede guardar vuelve al total anterior y avisa',
      build: build,
      setUp: () => when(
        () => setReaction(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure())),
      act: (bloc) =>
          bloc.add(ReactionToggled(post: post, type: ReactionType.support)),
      expect: () => [
        const ReactionState(
          changed: {'p1': PostReaction(mine: ReactionType.support, count: 4)},
        ),
        const ReactionState(
          changed: {'p1': PostReaction(count: 3)},
          noticeMessage: 'No pudimos guardar tu reacción. Inténtalo de nuevo.',
        ),
      ],
    );
  });

  group('quitar la reacción', () {
    final post = makePost('p1', reactions: 3, myReaction: ReactionType.thanks);

    blocTest<ReactionBloc, ReactionState>(
      'tocar la misma reacción la quita y resta uno al total',
      build: build,
      act: (bloc) =>
          bloc.add(ReactionToggled(post: post, type: ReactionType.thanks)),
      expect: () => [
        const ReactionState(changed: {'p1': PostReaction(count: 2)}),
      ],
      verify: (_) => verify(
        () => removeReaction(const RemoveReactionParams(postId: 'p1')),
      ).called(1),
    );

    blocTest<ReactionBloc, ReactionState>(
      'si no se puede quitar vuelve a la reacción anterior y avisa',
      build: build,
      setUp: () => when(
        () => removeReaction(any()),
      ).thenAnswer((_) async => const Left(ServerFailure())),
      act: (bloc) =>
          bloc.add(ReactionToggled(post: post, type: ReactionType.thanks)),
      expect: () => [
        const ReactionState(changed: {'p1': PostReaction(count: 2)}),
        const ReactionState(
          changed: {'p1': PostReaction(mine: ReactionType.thanks, count: 3)},
          noticeMessage: 'No pudimos quitar tu reacción. Inténtalo de nuevo.',
        ),
      ],
    );
  });

  group('cambiar de reacción', () {
    final post = makePost('p1', reactions: 5, myReaction: ReactionType.support);

    blocTest<ReactionBloc, ReactionState>(
      'elegir otra reemplaza la anterior y el total no cambia',
      build: build,
      act: (bloc) =>
          bloc.add(ReactionToggled(post: post, type: ReactionType.same)),
      expect: () => [
        const ReactionState(
          changed: {'p1': PostReaction(mine: ReactionType.same, count: 5)},
        ),
      ],
      verify: (_) {
        verify(
          () => setReaction(
            const SetReactionParams(postId: 'p1', type: ReactionType.same),
          ),
        ).called(1);
        verifyNever(() => removeReaction(any()));
      },
    );
  });

  blocTest<ReactionBloc, ReactionState>(
    'cada publicación lleva su propia cuenta',
    build: build,
    act: (bloc) {
      bloc.add(
        ReactionToggled(
          post: makePost('p1', reactions: 1),
          type: ReactionType.support,
        ),
      );
      bloc.add(
        ReactionToggled(
          post: makePost('p2', reactions: 7),
          type: ReactionType.thanks,
        ),
      );
    },
    skip: 1,
    expect: () => [
      const ReactionState(
        changed: {
          'p1': PostReaction(mine: ReactionType.support, count: 2),
          'p2': PostReaction(mine: ReactionType.thanks, count: 8),
        },
      ),
    ],
  );

  blocTest<ReactionBloc, ReactionState>(
    'dos toques seguidos dejan la publicación como estaba',
    build: build,
    act: (bloc) {
      final post = makePost('p1', reactions: 4);
      bloc.add(ReactionToggled(post: post, type: ReactionType.support));
      // El segundo toque parte de lo que ya se ve, no de lo que trajo el feed.
      bloc.add(ReactionToggled(post: post, type: ReactionType.support));
    },
    skip: 1,
    expect: () => [
      const ReactionState(changed: {'p1': PostReaction(count: 4)}),
    ],
  );

  blocTest<ReactionBloc, ReactionState>(
    'el aviso se puede quitar después de mostrarlo',
    build: build,
    seed: () => const ReactionState(
      changed: {'p1': PostReaction(count: 3)},
      noticeMessage: 'No pudimos guardar tu reacción. Inténtalo de nuevo.',
    ),
    act: (bloc) => bloc.add(const ReactionNoticeDismissed()),
    expect: () => [
      const ReactionState(changed: {'p1': PostReaction(count: 3)}),
    ],
  );
}
