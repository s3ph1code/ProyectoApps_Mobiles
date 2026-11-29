import 'package:equatable/equatable.dart';

import '../../domain/entities/community_category.dart';

sealed class TopicsState extends Equatable {
  const TopicsState();

  @override
  List<Object?> get props => [];
}

class TopicsLoading extends TopicsState {
  const TopicsLoading();
}

/// Las categorías de la comunidad y cuáles sigue la usuaria.
class TopicsLoaded extends TopicsState {
  final List<CommunityCategory> categories;
  final Set<String> followedIds;
  final String? noticeMessage;

  const TopicsLoaded({
    required this.categories,
    required this.followedIds,
    this.noticeMessage,
  });

  bool isFollowed(String categoryId) => followedIds.contains(categoryId);

  /// Las categorías seguidas, en el orden en que se muestran.
  List<CommunityCategory> get followed =>
      categories.where((c) => followedIds.contains(c.id)).toList();

  TopicsLoaded copyWith({
    Set<String>? followedIds,
    String? Function()? noticeMessage,
  }) {
    return TopicsLoaded(
      categories: categories,
      followedIds: followedIds ?? this.followedIds,
      noticeMessage: noticeMessage != null
          ? noticeMessage()
          : this.noticeMessage,
    );
  }

  @override
  List<Object?> get props => [categories, followedIds, noticeMessage];
}

class TopicsFailure extends TopicsState {
  final String message;

  const TopicsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
