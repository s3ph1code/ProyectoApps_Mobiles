import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/follow_topic.dart';
import '../../domain/usecases/get_community_categories.dart';
import '../../domain/usecases/get_followed_topics.dart';
import '../../domain/usecases/unfollow_topic.dart';
import 'topics_event.dart';
import 'topics_state.dart';

/// Los temas de la comunidad y los que sigue la usuaria. Seguir o dejar de
/// seguir se ve al instante y vuelve atrás si el servidor lo rechaza.
class TopicsBloc extends Bloc<TopicsEvent, TopicsState> {
  final GetCommunityCategories getCommunityCategories;
  final GetFollowedTopics getFollowedTopics;
  final FollowTopic followTopic;
  final UnfollowTopic unfollowTopic;

  TopicsBloc({
    required this.getCommunityCategories,
    required this.getFollowedTopics,
    required this.followTopic,
    required this.unfollowTopic,
  }) : super(const TopicsLoading()) {
    on<TopicsRequested>(_onRequested);
    on<TopicFollowToggled>(_onFollowToggled);
    on<TopicsNoticeDismissed>(_onNoticeDismissed);
  }

  Future<void> _onRequested(
    TopicsRequested event,
    Emitter<TopicsState> emit,
  ) async {
    emit(const TopicsLoading());

    final categoriesResult = await getCommunityCategories(const NoParams());
    final categories = categoriesResult.fold((_) => null, (value) => value);
    if (categories == null) {
      emit(TopicsFailure(categoriesResult.fold((f) => f.message, (_) => '')));
      return;
    }

    final followedResult = await getFollowedTopics(const NoParams());

    followedResult.fold(
      (failure) => emit(TopicsFailure(failure.message)),
      (followed) =>
          emit(TopicsLoaded(categories: categories, followedIds: followed)),
    );
  }

  Future<void> _onFollowToggled(
    TopicFollowToggled event,
    Emitter<TopicsState> emit,
  ) async {
    final current = state;
    if (current is! TopicsLoaded) return;

    final following = current.isFollowed(event.categoryId);
    final updated = Set<String>.from(current.followedIds);
    following
        ? updated.remove(event.categoryId)
        : updated.add(event.categoryId);

    emit(current.copyWith(followedIds: updated, noticeMessage: () => null));

    final params = TopicParams(categoryId: event.categoryId);
    final result = following
        ? await unfollowTopic(params)
        : await followTopic(params);

    result.fold(
      (failure) => emit(
        current.copyWith(
          followedIds: current.followedIds,
          noticeMessage: () => following
              ? 'No pudimos dejar de seguir el tema. Inténtalo de nuevo.'
              : 'No pudimos seguir el tema. Inténtalo de nuevo.',
        ),
      ),
      (_) {},
    );
  }

  void _onNoticeDismissed(
    TopicsNoticeDismissed event,
    Emitter<TopicsState> emit,
  ) {
    final current = state;
    if (current is! TopicsLoaded) return;

    emit(current.copyWith(noticeMessage: () => null));
  }
}
