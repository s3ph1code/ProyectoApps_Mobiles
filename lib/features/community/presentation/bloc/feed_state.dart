import 'package:equatable/equatable.dart';

import '../../domain/entities/community_category.dart';
import '../../domain/entities/post.dart';

sealed class FeedState extends Equatable {
  const FeedState();

  @override
  List<Object?> get props => [];
}

class FeedInitial extends FeedState {
  const FeedInitial();
}

class FeedLoading extends FeedState {
  const FeedLoading();
}

/// Feed cargado. [selectedCategoryId] en `null` es «Todas».
///
/// [isReloading] marca un cambio de filtro o una actualización, para no
/// esconder los chips mientras llega la primera página. [loadMoreError]
/// guarda el error de la página siguiente sin perder lo que ya se ve.
class FeedLoaded extends FeedState {
  final List<CommunityCategory> categories;
  final List<Post> posts;
  final String? selectedCategoryId;

  /// Los temas que sigue la usuaria, cuando el filtro es «Mis temas». Vacío
  /// con cualquier otro filtro.
  final List<String> myTopicIds;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isReloading;
  final String? loadMoreError;

  const FeedLoaded({
    required this.categories,
    required this.posts,
    this.selectedCategoryId,
    this.myTopicIds = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isReloading = false,
    this.loadMoreError,
  });

  bool get isEmpty => posts.isEmpty;

  bool get onlyMyTopics => myTopicIds.isNotEmpty;

  FeedLoaded copyWith({
    List<Post>? posts,
    String? selectedCategoryId,
    bool clearCategory = false,
    List<String>? myTopicIds,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isReloading,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return FeedLoaded(
      categories: categories,
      posts: posts ?? this.posts,
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      myTopicIds: myTopicIds ?? this.myTopicIds,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isReloading: isReloading ?? this.isReloading,
      loadMoreError: clearLoadMoreError
          ? null
          : (loadMoreError ?? this.loadMoreError),
    );
  }

  @override
  List<Object?> get props => [
    categories,
    posts,
    selectedCategoryId,
    myTopicIds,
    hasMore,
    isLoadingMore,
    isReloading,
    loadMoreError,
  ];
}

class FeedFailure extends FeedState {
  final String message;

  const FeedFailure(this.message);

  @override
  List<Object?> get props => [message];
}
